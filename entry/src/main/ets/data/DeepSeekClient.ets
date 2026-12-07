import { http } from '@kit.NetworkKit';

export class DeepSeekMessage {
  role: 'system' | 'user' | 'assistant' = 'user';
  content: string = '';
}

interface DeepSeekChoice {
  message: DeepSeekMessage;
}

interface DeepSeekResponse {
  choices: Array<DeepSeekChoice>;
}

interface RequestData {
  model: string;
  messages: Array<DeepSeekMessage>;
  temperature: number;
  max_tokens: number;
}

export class DeepSeekClient {
  private static instance: DeepSeekClient | null = null;
  private static readonly API_URL = 'https://api.deepseek.com/v1/chat/completions';
  private static apiKey: string = '';

  static setApiKey(key: string): void {
    DeepSeekClient.apiKey = key.trim();
  }

  static getApiKey(): string {
    return DeepSeekClient.apiKey;
  }

  static getInstance(): DeepSeekClient {
    if (DeepSeekClient.instance === null) {
      DeepSeekClient.instance = new DeepSeekClient();
    }
    return DeepSeekClient.instance;
  }

  async chat(messages: Array<DeepSeekMessage>): Promise<string> {
    if (!DeepSeekClient.apiKey || DeepSeekClient.apiKey.trim().length === 0) {
      console.error('DeepSeekClient: Missing API key configuration');
      return '请先在本地配置 DeepSeek API Key 后再使用 AI 咨询功能。';
    }

    const httpRequest = http.createHttp();
    try {
      const systemMessage = new DeepSeekMessage();
      systemMessage.role = 'system';
      systemMessage.content = '你是一个专业的宠物医生助手，可以回答关于宠物健康、喂养、行为等方面的问题。';

      const allMessages = [systemMessage, ...messages];

      const requestData: RequestData = {
        model: 'deepseek-chat',
        messages: allMessages,
        temperature: 0.7,
        max_tokens: 2000
      };

      const response = await httpRequest.request(DeepSeekClient.API_URL, {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${DeepSeekClient.apiKey}`
        },
        extraData: JSON.stringify(requestData)
      });

      if (response.responseCode === 200 && response.result) {
        const data = JSON.parse(response.result as string) as DeepSeekResponse;
        if (data.choices && data.choices.length > 0 && data.choices[0].message) {
          return data.choices[0].message.content;
        }
      }

      console.error('DeepSeekClient: API error', response.responseCode);
      return '抱歉，我现在无法回答你的问题，请稍后再试。';
    } catch (error) {
      console.error('DeepSeekClient: Request failed', error);
      return '抱歉，发生了网络错误，请稍后再试。';
    } finally {
      httpRequest.destroy();
    }
  }

  async chatStream(
    messages: Array<DeepSeekMessage>,
    onChunk: (chunk: string) => void,
    onComplete: (fullText: string) => void,
    onError: (error: Error) => void
  ): Promise<void> {
    try {
      const response = await this.chat(messages);
      onChunk(response);
      onComplete(response);
    } catch (error) {
      console.error('DeepSeekClient: Stream failed', error);
      onError(new Error('Stream request failed'));
    }
  }
}
