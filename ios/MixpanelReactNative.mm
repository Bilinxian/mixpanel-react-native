#import <Foundation/Foundation.h>
#import <React/RCTBridgeModule.h>
#import <Mixpanel/Mixpanel.h>
#import <MixpanelReactNativeSpec/MixpanelReactNativeSpec.h>

static const NSUInteger kMPDefaultFlushInterval = 60;

// Spec 中任意类型参数以单元素数组传入，取第 0 个还原
static id MPUnbox(NSArray *box)
{
  return box.firstObject ?: (id)NSNull.null;
}

static NSMutableDictionary<NSString *, Mixpanel *> *MPRegistry(void)
{
  static NSMutableDictionary *registry;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    registry = [NSMutableDictionary dictionary];
  });
  return registry;
}

static NSMutableDictionary<NSString *, id> *MPPeopleAutoProps(void)
{
  static NSMutableDictionary *props;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    props = [NSMutableDictionary dictionary];
  });
  return props;
}

static void MPSetAutomaticPeopleProperties(NSDictionary *properties)
{
  if (properties.count == 0) {
    return;
  }
  [MPPeopleAutoProps() addEntriesFromDictionary:properties];
}

static NSDictionary *MPMergePeopleProperties(NSDictionary *properties)
{
  NSMutableDictionary *merged = [NSMutableDictionary dictionaryWithDictionary:MPPeopleAutoProps()];
  if (properties.count > 0) {
    [merged addEntriesFromDictionary:properties];
  }
  return merged;
}

static Mixpanel *MPInstance(NSString *token)
{
  if (token.length == 0) {
    return nil;
  }
  return MPRegistry()[token];
}

@interface MixpanelReactNative : NSObject <NativeMixpanelReactNativeSpec>
@end

@implementation MixpanelReactNative

RCT_EXPORT_MODULE()

- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:
    (const facebook::react::ObjCTurboModule::InitParams &)params
{
  return std::make_shared<facebook::react::NativeMixpanelReactNativeSpecJSI>(params);
}

#pragma mark - Instance

- (void)initialize:(NSString *)token
    trackAutomaticEvents:(BOOL)trackAutomaticEvents
    optOutTrackingByDefault:(BOOL)optOutTrackingByDefault
              properties:(NSDictionary *)properties
               serverURL:(NSString *)serverURL
      useGzipCompression:(NSNumber *)useGzipCompression
                 resolve:(RCTPromiseResolveBlock)resolve
                  reject:(RCTPromiseRejectBlock)reject
{
  (void)useGzipCompression; // ObjC Mixpanel SDK 无此选项，忽略

  MPSetAutomaticPeopleProperties(properties);

  Mixpanel *instance = MPInstance(token);
  if (instance == nil) {
    // sharedInstanceWithToken 会按 token 复用已有实例
    instance = [Mixpanel sharedInstanceWithToken:token
                            trackAutomaticEvents:trackAutomaticEvents
                          optOutTrackingByDefault:optOutTrackingByDefault];
    instance.flushInterval = kMPDefaultFlushInterval;
    if (token.length > 0 && instance != nil) {
      MPRegistry()[token] = instance;
    }
  }

  if (serverURL.length > 0) {
    instance.serverURL = serverURL;
  }
  if (properties.count > 0) {
    [instance registerSuperProperties:properties];
  }

  resolve(@YES);
}

- (void)setServerURL:(NSString *)token
           serverURL:(NSString *)serverURL
             resolve:(RCTPromiseResolveBlock)resolve
              reject:(RCTPromiseRejectBlock)reject
{
  Mixpanel *instance = MPInstance(token);
  if (instance != nil) {
    instance.serverURL = serverURL;
  }
  resolve(nil);
}

- (void)setLoggingEnabled:(NSString *)token
           loggingEnabled:(BOOL)loggingEnabled
                  resolve:(RCTPromiseResolveBlock)resolve
                   reject:(RCTPromiseRejectBlock)reject
{
  Mixpanel *instance = MPInstance(token);
  if (instance != nil) {
    instance.enableLogging = loggingEnabled;
  }
  resolve(nil);
}

- (void)setFlushOnBackground:(NSString *)token
           flushOnBackground:(BOOL)flushOnBackground
                     resolve:(RCTPromiseResolveBlock)resolve
                      reject:(RCTPromiseRejectBlock)reject
{
  Mixpanel *instance = MPInstance(token);
  if (instance != nil) {
    instance.flushOnBackground = flushOnBackground;
  }
  resolve(nil);
}

- (void)setUseIpAddressForGeolocation:(NSString *)token
          useIpAddressForGeolocation:(BOOL)useIpAddressForGeolocation
                             resolve:(RCTPromiseResolveBlock)resolve
                              reject:(RCTPromiseRejectBlock)reject
{
  Mixpanel *instance = MPInstance(token);
  if (instance != nil) {
    instance.useIPAddressForGeoLocation = useIpAddressForGeolocation;
  }
  resolve(nil);
}

- (void)setFlushBatchSize:(NSString *)token
           flushBatchSize:(double)flushBatchSize
                  resolve:(RCTPromiseResolveBlock)resolve
                   reject:(RCTPromiseRejectBlock)reject
{
  (void)token;
  (void)flushBatchSize; // ObjC Mixpanel SDK 无 flushBatchSize
  resolve(nil);
}

#pragma mark - Opt out

- (void)optOutTracking:(NSString *)token
               resolve:(RCTPromiseResolveBlock)resolve
                reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token) optOutTracking];
  resolve(nil);
}

- (void)hasOptedOutTracking:(NSString *)token
                    resolve:(RCTPromiseResolveBlock)resolve
                     reject:(RCTPromiseRejectBlock)reject
{
  Mixpanel *instance = MPInstance(token);
  resolve(@(instance != nil ? [instance hasOptedOutTracking] : NO));
}

- (void)optInTracking:(NSString *)token
              resolve:(RCTPromiseResolveBlock)resolve
               reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token) optInTracking];
  resolve(nil);
}

#pragma mark - Track / Timing

- (void)track:(NSString *)token
        event:(NSString *)event
   properties:(NSDictionary *)properties
      resolve:(RCTPromiseResolveBlock)resolve
       reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token) track:event properties:properties];
  resolve(nil);
}

- (void)timeEvent:(NSString *)token
            event:(NSString *)event
          resolve:(RCTPromiseResolveBlock)resolve
           reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token) timeEvent:event];
  resolve(nil);
}

- (void)eventElapsedTime:(NSString *)token
                   event:(NSString *)event
                 resolve:(RCTPromiseResolveBlock)resolve
                  reject:(RCTPromiseRejectBlock)reject
{
  Mixpanel *instance = MPInstance(token);
  resolve(@(instance != nil ? [instance eventElapsedTime:event] : 0));
}

#pragma mark - Identity

- (void)identify:(NSString *)token
      distinctId:(NSString *)distinctId
         resolve:(RCTPromiseResolveBlock)resolve
          reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token) identify:distinctId];
  resolve(nil);
}

- (void)alias:(NSString *)token
        alias:(NSString *)alias
   distinctId:(NSString *)distinctId
      resolve:(RCTPromiseResolveBlock)resolve
       reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token) createAlias:alias forDistinctID:distinctId];
  resolve(nil);
}

- (void)flush:(NSString *)token
      resolve:(RCTPromiseResolveBlock)resolve
       reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token) flush];
  resolve(nil);
}

- (void)reset:(NSString *)token
      resolve:(RCTPromiseResolveBlock)resolve
       reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token) reset];
  resolve(nil);
}

- (void)getDistinctId:(NSString *)token
              resolve:(RCTPromiseResolveBlock)resolve
               reject:(RCTPromiseRejectBlock)reject
{
  resolve(MPInstance(token).distinctId);
}

- (void)getDeviceId:(NSString *)token
            resolve:(RCTPromiseResolveBlock)resolve
             reject:(RCTPromiseRejectBlock)reject
{
  resolve(MPInstance(token).anonymousId);
}

#pragma mark - Super Properties

- (void)registerSuperProperties:(NSString *)token
                     properties:(NSDictionary *)properties
                        resolve:(RCTPromiseResolveBlock)resolve
                         reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token) registerSuperProperties:properties];
  resolve(nil);
}

- (void)registerSuperPropertiesOnce:(NSString *)token
                         properties:(NSDictionary *)properties
                            resolve:(RCTPromiseResolveBlock)resolve
                             reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token) registerSuperPropertiesOnce:properties];
  resolve(nil);
}

- (void)getSuperProperties:(NSString *)token
                   resolve:(RCTPromiseResolveBlock)resolve
                    reject:(RCTPromiseRejectBlock)reject
{
  Mixpanel *instance = MPInstance(token);
  resolve(instance != nil ? [instance currentSuperProperties] : @{});
}

- (void)unregisterSuperProperty:(NSString *)token
                   propertyName:(NSString *)propertyName
                        resolve:(RCTPromiseResolveBlock)resolve
                         reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token) unregisterSuperProperty:propertyName];
  resolve(nil);
}

- (void)clearSuperProperties:(NSString *)token
                     resolve:(RCTPromiseResolveBlock)resolve
                      reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token) clearSuperProperties];
  resolve(nil);
}

#pragma mark - People

- (void)setPeopleProperties:(NSString *)token
                 properties:(NSDictionary *)properties
                    resolve:(RCTPromiseResolveBlock)resolve
                     reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token).people set:MPMergePeopleProperties(properties)];
  resolve(nil);
}

- (void)setOnce:(NSString *)token
     properties:(NSDictionary *)properties
        resolve:(RCTPromiseResolveBlock)resolve
         reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token).people setOnce:MPMergePeopleProperties(properties)];
  resolve(nil);
}

- (void)unset:(NSString *)token
 propertyName:(NSString *)propertyName
      resolve:(RCTPromiseResolveBlock)resolve
       reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token).people unset:@[ propertyName ?: @"" ]];
  resolve(nil);
}

- (void)increment:(NSString *)token
       properties:(NSDictionary *)properties
          resolve:(RCTPromiseResolveBlock)resolve
           reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token).people increment:properties];
  resolve(nil);
}

- (void)append:(NSString *)token
          name:(NSString *)name
      valueBox:(NSArray *)valueBox
       resolve:(RCTPromiseResolveBlock)resolve
        reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token).people append:@{name : MPUnbox(valueBox)}];
  resolve(nil);
}

- (void)remove:(NSString *)token
          name:(NSString *)name
      valueBox:(NSArray *)valueBox
       resolve:(RCTPromiseResolveBlock)resolve
        reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token).people remove:@{name : MPUnbox(valueBox)}];
  resolve(nil);
}

- (void)unionValues:(NSString *)token
               name:(NSString *)name
              value:(NSArray *)value
            resolve:(RCTPromiseResolveBlock)resolve
             reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token).people union:@{name : (value ?: @[])}];
  resolve(nil);
}

- (void)trackCharge:(NSString *)token
             amount:(double)amount
         properties:(NSDictionary *)properties
            resolve:(RCTPromiseResolveBlock)resolve
             reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token).people trackCharge:@(amount) withProperties:properties];
  resolve(nil);
}

- (void)clearCharges:(NSString *)token
             resolve:(RCTPromiseResolveBlock)resolve
              reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token).people clearCharges];
  resolve(nil);
}

- (void)deleteUser:(NSString *)token
           resolve:(RCTPromiseResolveBlock)resolve
            reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token).people deleteUser];
  resolve(nil);
}

#pragma mark - Group

- (MixpanelGroup *)mixpanelGroup:(NSString *)token
                        groupKey:(NSString *)groupKey
                         groupID:(id)groupID
{
  Mixpanel *instance = MPInstance(token);
  if (instance == nil || groupID == nil || groupID == (id)NSNull.null) {
    return nil;
  }
  return [instance getGroup:groupKey groupID:groupID];
}

- (void)trackWithGroups:(NSString *)token
                  event:(NSString *)event
             properties:(NSDictionary *)properties
                 groups:(NSDictionary *)groups
                resolve:(RCTPromiseResolveBlock)resolve
                 reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token) trackWithGroups:event properties:properties groups:groups];
  resolve(nil);
}

- (void)setGroup:(NSString *)token
        groupKey:(NSString *)groupKey
      groupIDBox:(NSArray *)groupIDBox
         resolve:(RCTPromiseResolveBlock)resolve
          reject:(RCTPromiseRejectBlock)reject
{
  id groupID = MPUnbox(groupIDBox);
  Mixpanel *instance = MPInstance(token);
  if ([groupID isKindOfClass:[NSArray class]]) {
    [instance setGroup:groupKey groupIDs:groupID];
  } else {
    [instance setGroup:groupKey groupID:groupID];
  }
  resolve(nil);
}

- (void)addGroup:(NSString *)token
        groupKey:(NSString *)groupKey
      groupIDBox:(NSArray *)groupIDBox
         resolve:(RCTPromiseResolveBlock)resolve
          reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token) addGroup:groupKey groupID:MPUnbox(groupIDBox)];
  resolve(nil);
}

- (void)removeGroup:(NSString *)token
           groupKey:(NSString *)groupKey
         groupIDBox:(NSArray *)groupIDBox
            resolve:(RCTPromiseResolveBlock)resolve
             reject:(RCTPromiseRejectBlock)reject
{
  [MPInstance(token) removeGroup:groupKey groupID:MPUnbox(groupIDBox)];
  resolve(nil);
}

- (void)deleteGroup:(NSString *)token
           groupKey:(NSString *)groupKey
         groupIDBox:(NSArray *)groupIDBox
            resolve:(RCTPromiseResolveBlock)resolve
             reject:(RCTPromiseRejectBlock)reject
{
  [[self mixpanelGroup:token groupKey:groupKey groupID:MPUnbox(groupIDBox)] deleteGroup];
  resolve(nil);
}

- (void)groupSetProperties:(NSString *)token
                  groupKey:(NSString *)groupKey
                groupIDBox:(NSArray *)groupIDBox
                properties:(NSDictionary *)properties
                   resolve:(RCTPromiseResolveBlock)resolve
                    reject:(RCTPromiseRejectBlock)reject
{
  [[self mixpanelGroup:token groupKey:groupKey groupID:MPUnbox(groupIDBox)] set:properties];
  resolve(nil);
}

- (void)groupSetPropertyOnce:(NSString *)token
                    groupKey:(NSString *)groupKey
                  groupIDBox:(NSArray *)groupIDBox
                  properties:(NSDictionary *)properties
                     resolve:(RCTPromiseResolveBlock)resolve
                      reject:(RCTPromiseRejectBlock)reject
{
  [[self mixpanelGroup:token groupKey:groupKey groupID:MPUnbox(groupIDBox)] setOnce:properties];
  resolve(nil);
}

- (void)groupUnsetProperty:(NSString *)token
                  groupKey:(NSString *)groupKey
                groupIDBox:(NSArray *)groupIDBox
              propertyName:(NSString *)propertyName
                   resolve:(RCTPromiseResolveBlock)resolve
                    reject:(RCTPromiseRejectBlock)reject
{
  [[self mixpanelGroup:token groupKey:groupKey groupID:MPUnbox(groupIDBox)] unset:propertyName];
  resolve(nil);
}

- (void)groupRemovePropertyValue:(NSString *)token
                        groupKey:(NSString *)groupKey
                      groupIDBox:(NSArray *)groupIDBox
                            name:(NSString *)name
                        valueBox:(NSArray *)valueBox
                         resolve:(RCTPromiseResolveBlock)resolve
                          reject:(RCTPromiseRejectBlock)reject
{
  [[self mixpanelGroup:token groupKey:groupKey groupID:MPUnbox(groupIDBox)] remove:name
                                                                             value:MPUnbox(valueBox)];
  resolve(nil);
}

- (void)groupUnionProperty:(NSString *)token
                  groupKey:(NSString *)groupKey
                groupIDBox:(NSArray *)groupIDBox
                      name:(NSString *)name
                    values:(NSArray *)values
                   resolve:(RCTPromiseResolveBlock)resolve
                    reject:(RCTPromiseRejectBlock)reject
{
  [[self mixpanelGroup:token groupKey:groupKey groupID:MPUnbox(groupIDBox)] union:name
                                                                            values:(values ?: @[])];
  resolve(nil);
}

@end
