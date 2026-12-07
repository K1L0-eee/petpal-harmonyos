import { Product, ProductCategory } from './Product';
import { PetService, ServiceType } from './PetService';
import { Pet, PetType, Gender } from './Pet';
import { HealthRecord, HealthRecordType } from './HealthRecord';
import { CartItem } from './CartItem';
import { Order, OrderStatus } from './Order';

export class MockDataRepository {
  static async getAIChatResponse(message: string): Promise<string> {
    await new Promise<void>((resolve) => setTimeout(resolve, 1000));
    
    if (message.includes('呕吐') || message.includes('吐')) {
      return '您的宠物出现呕吐症状，可能的原因有：\n1. 饮食不当（吃了过多或不适合的食物）\n2. 消化系统问题\n3. 感染或寄生虫\n\n建议：\n- 暂时禁食12小时，但要保证饮水\n- 观察是否有其他症状（腹泻、发热等）\n- 如果症状持续或加重，请及时就医\n\n用药建议：请在兽医指导下使用药物，不要自行给宠物用药。';
    } else if (message.includes('拉稀') || message.includes('腹泻')) {
      return '宠物腹泻可能由以下原因引起：\n1. 食物过敏或不耐受\n2. 细菌/病毒感染\n3. 肠道寄生虫\n\n护理方案：\n- 提供充足的清洁饮水\n- 给予易消化的食物（如白米饭+煮熟的鸡肉）\n- 注意观察粪便性状和频率\n\n如症状超过24小时，请立即带宠物去医院检查。';
    } else if (message.includes('皮肤病') || message.includes('掉毛')) {
      return '宠物皮肤问题常见原因：\n1. 真菌感染（猫癣等）\n2. 寄生虫（跳蚤、螨虫）\n3. 过敏反应\n\n建议：\n- 保持宠物生活环境清洁干燥\n- 定期驱虫\n- 如发现皮肤红肿、脱毛、结痂，请及时就医确诊\n\n不要随意使用人用皮肤病药物。';
    } else if (message.includes('训练')) {
      return '宠物训练小贴士：\n1. 正向激励：用零食和表扬奖励正确行为\n2. 一致性：全家统一训练口令和规则\n3. 简短多次：每次训练5-10分钟，每天多次\n4. 耐心：给宠物足够的学习时间\n\n有什么具体的训练问题需要帮助吗？比如如厕训练、坐下、握手等。';
    } else if (message.includes('喂养')) {
      return '科学喂养建议：\n1. 定时定量：每天固定时间喂食\n2. 选择适合宠物年龄和品种的粮食\n3. 不要喂食人的食物（尤其是巧克力、葡萄、洋葱等对宠物有毒的食物）\n4. 保证充足的清洁饮水\n5. 控制体重，避免过度肥胖\n\n您的宠物是什么品种和年龄呢？我可以给您更具体的建议。';
    } else {
      return '您好！我是宠小伴的AI宠物医生，很高兴为您服务。\n\n您可以告诉我：\n- 宠物的症状（如呕吐、腹泻、食欲不振等）\n- 行为问题（如拆家、乱叫、不亲人等）\n- 喂养咨询\n- 训练建议\n\n请详细描述您的问题，我会尽力为您提供帮助！';
    }
  }

  static getNearbyServices(): PetService[] {
    const result: PetService[] = [];
    
    const service1 = new PetService();
    service1.id = '1';
    service1.name = '宠爱宠物医院';
    service1.type = ServiceType.HOSPITAL;
    service1.address = '北京市朝阳区建国路88号';
    service1.distance = 0.8;
    service1.rating = 4.8;
    service1.reviewCount = 326;
    service1.priceRange = '¥¥';
    service1.imageUrl = '';
    service1.phone = '010-12345678';
    service1.openingHours = '09:00-21:00';
    service1.services = ['全科诊疗', '疫苗接种', '外科手术', '24小时急诊'];
    service1.latitude = 39.9042;
    service1.longitude = 116.4074;
    result.push(service1);

    const service2 = new PetService();
    service2.id = '2';
    service2.name = '萌宠SPA生活馆';
    service2.type = ServiceType.GROOMING;
    service2.address = '北京市朝阳区三里屯路19号';
    service2.distance = 1.2;
    service2.rating = 4.9;
    service2.reviewCount = 218;
    service2.priceRange = '¥¥¥';
    service2.imageUrl = '';
    service2.phone = '010-87654321';
    service2.openingHours = '10:00-20:00';
    service2.services = ['洗浴', '美容造型', 'SPA', '指甲修剪'];
    service2.latitude = 39.9289;
    service2.longitude = 116.4473;
    result.push(service2);

    const service3 = new PetService();
    service3.id = '3';
    service3.name = '安心宠物寄养中心';
    service3.type = ServiceType.BOARDING;
    service3.address = '北京市朝阳区望京SOHO';
    service3.distance = 2.5;
    service3.rating = 4.6;
    service3.reviewCount = 156;
    service3.priceRange = '¥¥';
    service3.imageUrl = '';
    service3.phone = '010-55667788';
    service3.openingHours = '24小时';
    service3.services = ['日托', '长期寄养', '遛狗', '喂食'];
    service3.latitude = 39.9892;
    service3.longitude = 116.4712;
    result.push(service3);

    const service4 = new PetService();
    service4.id = '4';
    service4.name = '宠物星球商城';
    service4.type = ServiceType.SHOP;
    service4.address = '北京市朝阳区大悦城';
    service4.distance = 1.8;
    service4.rating = 4.7;
    service4.reviewCount = 423;
    service4.priceRange = '¥-¥¥¥';
    service4.imageUrl = '';
    service4.phone = '010-99887766';
    service4.openingHours = '10:00-22:00';
    service4.services = ['食品', '用品', '玩具', '活体销售'];
    service4.latitude = 39.9389;
    service4.longitude = 116.5108;
    result.push(service4);

    return result;
  }

  static getProducts(): Product[] {
    const result: Product[] = [];

    const product1 = new Product();
    product1.id = '1';
    product1.name = '皇家狗粮 成犬通用型 2kg';
    product1.description = '专为成年犬设计，营养均衡，保持健康体态';
    product1.price = 128.0;
    product1.originalPrice = 168.0;
    product1.category = ProductCategory.FOOD;
    product1.images = [];
    product1.rating = 4.8;
    product1.reviewCount = 1256;
    product1.stock = 50;
    product1.tags = ['热销', '推荐'];
    product1.isOnSale = true;
    result.push(product1);

    const product2 = new Product();
    product2.id = '2';
    product2.name = '宠物猫零食 冻干鸡肉粒 100g';
    product2.description = '100%纯鸡肉，冻干工艺，营养美味';
    product2.price = 39.9;
    product2.originalPrice = 59.9;
    product2.category = ProductCategory.TREATS;
    product2.images = [];
    product2.rating = 4.9;
    product2.reviewCount = 892;
    product2.stock = 200;
    product2.tags = ['新品', '热销'];
    product2.isOnSale = true;
    result.push(product2);

    const product3 = new Product();
    product3.id = '3';
    product3.name = '宠物发声玩具 耐咬橡胶球';
    product3.description = '适合中大型犬，耐咬材质，发声设计';
    product3.price = 29.9;
    product3.originalPrice = 39.9;
    product3.category = ProductCategory.TOYS;
    product3.images = [];
    product3.rating = 4.6;
    product3.reviewCount = 456;
    product3.stock = 100;
    product3.tags = ['耐咬'];
    product3.isOnSale = true;
    result.push(product3);

    const product4 = new Product();
    product4.id = '4';
    product4.name = '猫砂盆 全封闭防外溅';
    product4.description = '全封闭设计，防臭防外溅，大空间';
    product4.price = 158.0;
    product4.originalPrice = 198.0;
    product4.category = ProductCategory.SUPPLIES;
    product4.images = [];
    product4.rating = 4.7;
    product4.reviewCount = 623;
    product4.stock = 30;
    product4.tags = ['推荐'];
    product4.isOnSale = true;
    result.push(product4);

    const product5 = new Product();
    product5.id = '5';
    product5.name = '宠物益生菌 调理肠胃';
    product5.description = '改善腹泻便秘，增强免疫力';
    product5.price = 68.0;
    product5.originalPrice = 88.0;
    product5.category = ProductCategory.HEALTH;
    product5.images = [];
    product5.rating = 4.8;
    product5.reviewCount = 345;
    product5.stock = 80;
    product5.tags = ['保健'];
    product5.isOnSale = true;
    result.push(product5);

    const product6 = new Product();
    product6.id = '6';
    product6.name = '宠物沐浴露 抑菌除螨 500ml';
    product6.description = '天然植物配方，温和不刺激';
    product6.price = 45.0;
    product6.originalPrice = 65.0;
    product6.category = ProductCategory.GROOMING;
    product6.images = [];
    product6.rating = 4.5;
    product6.reviewCount = 234;
    product6.stock = 150;
    product6.tags = ['洗护'];
    product6.isOnSale = true;
    result.push(product6);

    return result;
  }

  static getQuickReplies(): string[] {
    return [
      '宠物呕吐怎么办',
      '狗狗拉稀怎么处理',
      '猫咪皮肤病',
      '如何训练狗狗',
      '科学喂养建议'
    ];
  }

  static getPets(): Pet[] {
    return [];
  }

  static getHealthRecords(): HealthRecord[] {
    const result: HealthRecord[] = [];

    const record1 = new HealthRecord();
    record1.id = 1;
    record1.petId = '1';
    record1.title = '年度体检';
    record1.description = '一切正常，建议继续保持';
    record1.date = new Date('2024-01-10').getTime();
    record1.type = HealthRecordType.CHECKUP;
    record1.veterinarian = '张医生';
    result.push(record1);

    const record2 = new HealthRecord();
    record2.id = 2;
    record2.petId = '1';
    record2.title = '狂犬疫苗接种';
    record2.description = '第三针狂犬疫苗';
    record2.date = new Date('2024-02-15').getTime();
    record2.type = HealthRecordType.VACCINATION;
    record2.veterinarian = '李医生';
    result.push(record2);

    const record3 = new HealthRecord();
    record3.id = 3;
    record3.petId = '2';
    record3.title = '体内驱虫';
    record3.description = '常规体内驱虫';
    record3.date = new Date('2024-03-05').getTime();
    record3.type = HealthRecordType.TREATMENT;
    record3.veterinarian = '王医生';
    result.push(record3);

    return result;
  }

  static getCartItems(): CartItem[] {
    const result: CartItem[] = [];

    try {
      const item1 = new CartItem();
      item1.id = 1;
      item1.productId = '1';
      item1.productName = '皇家狗粮 成犬通用型 2kg';
      item1.productPrice = 128.0;
      item1.quantity = 2;
      result.push(item1);

      const item2 = new CartItem();
      item2.id = 2;
      item2.productId = '2';
      item2.productName = '宠物猫零食 冻干鸡肉粒 100g';
      item2.productPrice = 39.9;
      item2.quantity = 1;
      result.push(item2);
    } catch (error) {
      console.error('Error generating cart items:', JSON.stringify(error));
    }

    return result;
  }

  static getOrders(): Order[] {
    const result: Order[] = [];

    try {
      const order1 = new Order();
      order1.id = 1;
      order1.orderId = 'ORD001';
      order1.userId = 'user1';
      order1.totalAmount = 295.9;
      order1.status = OrderStatus.COMPLETED;
      order1.createAt = new Date('2024-03-01').getTime();
      result.push(order1);

      const order2 = new Order();
      order2.id = 2;
      order2.orderId = 'ORD002';
      order2.userId = 'user1';
      order2.totalAmount = 128.0;
      order2.status = OrderStatus.SHIPPED;
      order2.createAt = new Date('2024-03-10').getTime();
      result.push(order2);
    } catch (error) {
      console.error('Error generating orders:', JSON.stringify(error));
    }

    return result;
  }
}
