import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { loadEtsModule } from './_ets_loader.mjs';

function createMockEnv(responder) {
  const calls = [];
  let createCount = 0;
  let destroyCount = 0;
  const errors = [];

  const mockHttp = {
    RequestMethod: { POST: 'POST' },
    createHttp() {
      createCount += 1;
      return {
        async request(url, options) {
          calls.push({ url, options });
          return responder(url, options);
        },
        destroy() {
          destroyCount += 1;
        },
      };
    },
  };

  const mockConsole = {
    error: (...args) => errors.push(args.map(String).join(' ')),
    info: () => {},
    log: () => {},
  };

  const mod = loadEtsModule('entry/src/main/ets/data/DeepSeekClient.ets', {
    http: mockHttp,
    console: mockConsole,
  });

  return {
    mod,
    calls,
    errors,
    stats: () => ({ createCount, destroyCount }),
  };
}

describe('DeepSeekClient - API Contract, Fallback & Resource Cleanup', () => {
  it('blocks outgoing HTTP request when API key is not configured', async () => {
    const env = createMockEnv(async () => ({ responseCode: 200, result: '{}' }));
    const client = env.mod.DeepSeekClient.getInstance();
    env.mod.DeepSeekClient.setApiKey('');

    const msg = new env.mod.DeepSeekMessage();
    msg.role = 'user';
    msg.content = '猫咪不爱喝水怎么办？';

    const reply = await client.chat([msg]);
    assert.match(reply, /配置 DeepSeek API Key/);
    assert.equal(env.calls.length, 0);
    assert.equal(env.stats().createCount, 0);
    assert.ok(env.errors.some((e) => e.includes('Missing API key')));
  });

  it('prepends veterinary system prompt on HTTP 200 and destroys HttpRequest', async () => {
    const env = createMockEnv(async () => ({
      responseCode: 200,
      result: JSON.stringify({
        choices: [{ message: { role: 'assistant', content: '建议换用流动饮水机并搭配湿粮补水。' } }],
      }),
    }));
    const client = env.mod.DeepSeekClient.getInstance();
    env.mod.DeepSeekClient.setApiKey('test-local-placeholder-token');

    const userMsg = new env.mod.DeepSeekMessage();
    userMsg.role = 'user';
    userMsg.content = '猫咪饮水少怎么办？';

    const reply = await client.chat([userMsg]);
    assert.equal(reply, '建议换用流动饮水机并搭配湿粮补水。');
    assert.equal(env.calls.length, 1);
    assert.equal(env.calls[0].options.header.Authorization, 'Bearer test-local-placeholder-token');

    const payload = JSON.parse(env.calls[0].options.extraData);
    assert.equal(payload.model, 'deepseek-chat');
    assert.equal(payload.messages.length, 2);
    assert.equal(payload.messages[0].role, 'system');
    assert.match(payload.messages[0].content, /宠物医生助手/);
    assert.equal(payload.messages[1].content, '猫咪饮水少怎么办？');
    assert.deepEqual(env.stats(), { createCount: 1, destroyCount: 1 });
  });

  it('returns readable fallback on HTTP 429 rate-limit and HTTP 500 server error', async () => {
    for (const statusCode of [429, 500]) {
      const env = createMockEnv(async () => ({ responseCode: statusCode, result: 'error' }));
      const client = env.mod.DeepSeekClient.getInstance();
      env.mod.DeepSeekClient.setApiKey('test-local-placeholder-token');

      const msg = new env.mod.DeepSeekMessage();
      msg.content = '测试异常状态码';

      const reply = await client.chat([msg]);
      assert.equal(reply, '抱歉，我现在无法回答你的问题，请稍后再试。');
      assert.deepEqual(env.stats(), { createCount: 1, destroyCount: 1 });
      assert.ok(env.errors.some((e) => e.includes(String(statusCode))));
    }
  });

  it('returns readable fallback when choices array is empty on HTTP 200', async () => {
    const env = createMockEnv(async () => ({
      responseCode: 200,
      result: JSON.stringify({ choices: [] }),
    }));
    const client = env.mod.DeepSeekClient.getInstance();
    env.mod.DeepSeekClient.setApiKey('test-local-placeholder-token');

    const reply = await client.chat([]);
    assert.equal(reply, '抱歉，我现在无法回答你的问题，请稍后再试。');
    assert.deepEqual(env.stats(), { createCount: 1, destroyCount: 1 });
  });

  it('catches malformed JSON body safely and destroys HttpRequest', async () => {
    const env = createMockEnv(async () => ({
      responseCode: 200,
      result: '{broken-json',
    }));
    const client = env.mod.DeepSeekClient.getInstance();
    env.mod.DeepSeekClient.setApiKey('test-local-placeholder-token');

    const reply = await client.chat([]);
    assert.equal(reply, '抱歉，发生了网络错误，请稍后再试。');
    assert.deepEqual(env.stats(), { createCount: 1, destroyCount: 1 });
  });

  it('catches network rejection / timeout safely and destroys HttpRequest', async () => {
    const env = createMockEnv(async () => {
      throw new Error('ETIMEDOUT');
    });
    const client = env.mod.DeepSeekClient.getInstance();
    env.mod.DeepSeekClient.setApiKey('test-local-placeholder-token');

    const reply = await client.chat([]);
    assert.equal(reply, '抱歉，发生了网络错误，请稍后再试。');
    assert.deepEqual(env.stats(), { createCount: 1, destroyCount: 1 });
  });

  it('chatStream delivers chunk and fullText callbacks cleanly', async () => {
    const env = createMockEnv(async () => ({
      responseCode: 200,
      result: JSON.stringify({
        choices: [{ message: { role: 'assistant', content: '按时驱虫很重要。' } }],
      }),
    }));
    const client = env.mod.DeepSeekClient.getInstance();
    env.mod.DeepSeekClient.setApiKey('test-local-placeholder-token');

    const chunks = [];
    let completedText = '';
    let errObj = null;

    await client.chatStream(
      [],
      (c) => chunks.push(c),
      (full) => {
        completedText = full;
      },
      (e) => {
        errObj = e;
      }
    );

    assert.equal(errObj, null);
    assert.deepEqual(chunks, ['按时驱虫很重要。']);
    assert.equal(completedText, '按时驱虫很重要。');
  });
});
