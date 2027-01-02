/**
 * 南京晓庄学院校级融合门户。
 * 学校已于 2026-10-30 将原信息门户升级为融合门户；
 * 未登录时该地址会自动跳转到学校统一身份认证，
 * 账号登录、验证码登录、微信扫码登录都由学校官方页面处理。
 * 手机上的微信扫码登录需要另一台设备配合，优先用账号或验证码登录。
 */
export const PORTAL_URL: string = 'https://ehall.njxzc.edu.cn/';

/**
 * 门户页签显示的标题。
 */
export const PORTAL_NAME: string = '南京晓庄学院融合门户';

/**
 * 源码仓库地址，供“我的”页通知中心打开。
 */
export const GITHUB_REPO_URL: string = 'https://github.com/B747-ACC/NXXSJHB';

/**
 * 学生选课（教务处独立选课系统）。
 * 该站是 http 页面，自带学号 + 密码 + 验证码登录页（不走统一身份认证跳转）；
 * 页面按窗口宽度自动切换电脑/手机布局（宽度小于 1000px 时用手机版），
 * 因此 WebView 使用手机 UA 即可显示手机版，不需要再注入大段重排样式。
 */
export const XSXK_URL: string = 'http://xsxk.njxzc.edu.cn/xsxk/profile/index.html';

/**
 * 选课页签显示的标题。
 */
export const XSXK_NAME: string = '学生选课';

/**
 * 学校“应用访问控制”网关。
 * 融合门户里的服务入口最终都会跳到这个网关的 /app/<id>；
 * 首次直接进入 /app/... 会一直超时，需要先访问网关首页完成一次静默登录，
 * 后续服务入口才能正常打开。
 */
export const APPAS_HOME_URL: string = 'https://appas.appcasb.njxzc.edu.cn/';

/**
 * 胖乖生活「我的订单」H5 页面（只用于显示进行中的订单/登录）。
 */
export const PANGHUAI_ORDERS_URL: string =
  'https://h5.qiekj.com/#/pages/order/orderList/orderList';

/**
 * 胖乖 H5 登录页（更换账号时退出当前账号后进入）。
 */
export const PANGHUAI_LOGIN_URL: string = 'https://h5.qiekj.com/login';

/**
 * 胖乖生活官方支付宝小程序（实测可打开，进入“我的”页；首页/订单/钱包都在小程序内）。
 * H5 的扫码分支里出现过的另一个 appId 2021006136615166 目前会提示“暂不可使用”，所以用这个可用入口。
 */
export const PANGHUAI_ALIPAY_URI: string =
  'alipays://platformapi/startapp?appId=2018072460764274';

/**
 * 乐校通没有可嵌入的公开 H5。
 * 如果学校提供了可用的深链（App Linking / Deep Linking），填在这里，
 * “洗澡”页就会出现“打开乐校通”按钮；没有就留空。
 */
export const BATH_DEEP_LINK: string = '';

/**
 * “乐校通”支付宝小程序直达地址（appId=2021002121631750，打开到小程序首页）。
 * 实测可在真机上直接打开“乐校通”小程序首页（显示学校、洗澡/吹风入口）；
 * 支付宝官方支持第三方 App 通过 alipays:// 直接拉起已发布的小程序。
 * 如果以后乐校通更换了小程序 appId 或首页路径，改这里即可。
 */
export const BATH_LXT_ALIPAY_URI: string =
  'alipays://platformapi/startapp?appId=2021002121631750&page=pages%2Fhome%2Findex';

/**
 * 官网入口：四六级、教师资格考试的报名和成绩查询。
 * 这些页面有时会更换入口，若官网调整地址，只改这里即可。
 */
export const CET_REGISTER_URL: string = 'https://cet-bm.neea.edu.cn/';
export const CET_SCORE_URL: string = 'https://cet.neea.edu.cn/cet/';
export const NTCE_REGISTER_URL: string = 'https://ntcebmxt.neea.edu.cn/Home/IndexOfHome';
export const NTCE_SCORE_URL: string = 'https://ntce.neea.edu.cn/ntce/';

/**
 * 其他全国统一考试：计算机等级、普通话、英语专业四八级。
 * 英语专业四八级仅限英语专业学生；普通话直接进入省普通话报名系统。
 * 专四专八官方没有公开的网上查分入口，成绩由考点院校发布，因此这里链接官方说明页。
 */
export const NCRE_REGISTER_URL: string = 'https://ncre-bm.neea.cn/';
export const NCRE_SCORE_URL: string = 'https://ncre.neea.edu.cn/results/';
export const PSC_REGISTER_URL: string = 'https://jsprebm.cltt.org/pscweb/index.html';
export const PSC_SCORE_URL: string = 'https://www.cltt.org/#/scoreQuery';
export const TEM_URL: string = 'https://tem.fltonline.cn/';
export const TEM_SCORE_INFO_URL: string = 'https://tem.fltonline.cn/?p=75040';

/**
 * 内置 H5 广告域名清单。
 * 洗衣页会始终拦截命中这些域名的请求并返回 204，不再提供界面开关。
 * 如发现误伤登录、支付等关键流程，请用 ArkWeb DevTools 抓包后调整本清单。
 */
export const AD_HOSTS: string[] = [
  'doubleclick.net',
  'googlesyndication.com',
  'googleadservices.com',
  'gdt.qq.com',
  'e.qq.com',
  'tanx.com',
  'alimama.com',
  'ad.xiaomi.com',
  'ads.union.zj.pub'
];
