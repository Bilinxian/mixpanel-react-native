import {TurboModule, TurboModuleRegistry} from 'react-native';

// Android / iOS 共用一份 Spec；append / union / remove 统一为 (token, name, value)，
// iOS 原生端再组装成 {[name]: value} 交给 Mixpanel ObjC SDK。
// codegen 的 unknown（mixed）在 Java / ObjC 模块里会被当成对象，传字符串、数字会转换失败，
// 因此 groupID 等任意类型参数统一包成单元素数组（命名为 xxxBox），由 turboModuleAdapter 负责包装、原生端取第 0 个
export interface Spec extends TurboModule {
  initialize(
    token: string,
    trackAutomaticEvents: boolean,
    optOutTrackingByDefault: boolean,
    properties: Object,
    serverURL: string,
    useGzipCompression?: boolean,
  ): void;

  setServerURL(token: string, serverURL: string): void;
  setLoggingEnabled(token: string, loggingEnabled: boolean): void;
  setFlushOnBackground(token: string, flushOnBackground: boolean): void; // iOS only
  setUseIpAddressForGeolocation(token: string, useIpAddressForGeolocation: boolean): void;
  setFlushBatchSize(token: string, flushBatchSize: number): void;

  optOutTracking(token: string): void;
  hasOptedOutTracking(token: string): Promise<boolean>;
  optInTracking(token: string): void;

  track(token: string, event: string, properties: Object): void;
  timeEvent(token: string, event: string): void;
  eventElapsedTime(token: string, event: string): Promise<number>;

  identify(token: string, distinctId: string): void;
  alias(token: string, alias: string, distinctId: string): void;
  flush(token: string): void;
  reset(token: string): void;
  getDistinctId(token: string): Promise<string>;
  getDeviceId(token: string): Promise<string>;

  registerSuperProperties(token: string, properties: Object): void;
  registerSuperPropertiesOnce(token: string, properties: Object): void;
  getSuperProperties(token: string): Promise<Object>;
  unregisterSuperProperty(token: string, propertyName: string): void;
  clearSuperProperties(token: string): void;

  // set 会遮蔽 jsi::HostObject::set，在 -Werror -Woverloaded-virtual 下编译失败，原生方法名改为 setPeopleProperties，由 turboModuleAdapter 映射回 set
  setPeopleProperties(token: string, properties: Object): void;
  setOnce(token: string, properties: Object): void;
  unset(token: string, propertyName: string): void;
  increment(token: string, properties: Object): void;
  append(token: string, name: string, valueBox: Array<unknown>): void;
  remove(token: string, name: string, valueBox: Array<unknown>): void;
  // union 是 C++ 关键字，codegen 生成的 C++ Spec 会编译失败，原生方法名改为 unionValues，由 turboModuleAdapter 映射回 union
  unionValues(token: string, name: string, value: Array<unknown>): void;
  trackCharge(token: string, amount: number, properties: Object): void;
  clearCharges(token: string): void;
  deleteUser(token: string): void;

  trackWithGroups(token: string, event: string, properties: Object, groups: Object): void;
  setGroup(token: string, groupKey: string, groupIDBox: Array<unknown>): void;
  addGroup(token: string, groupKey: string, groupIDBox: Array<unknown>): void;
  removeGroup(token: string, groupKey: string, groupIDBox: Array<unknown>): void;
  deleteGroup(token: string, groupKey: string, groupIDBox: Array<unknown>): void;
  groupSetProperties(token: string, groupKey: string, groupIDBox: Array<unknown>, properties: Object): void;
  groupSetPropertyOnce(token: string, groupKey: string, groupIDBox: Array<unknown>, properties: Object): void;
  groupUnsetProperty(token: string, groupKey: string, groupIDBox: Array<unknown>, propertyName: string): void;
  groupRemovePropertyValue(
    token: string,
    groupKey: string,
    groupIDBox: Array<unknown>,
    name: string,
    valueBox: Array<unknown>,
  ): void;
  groupUnionProperty(
    token: string,
    groupKey: string,
    groupIDBox: Array<unknown>,
    name: string,
    values: Array<unknown>,
  ): void;
}

export default TurboModuleRegistry.getEnforcing<Spec>('MixpanelReactNative');
