#ifndef MIPBridge_h
#define MIPBridge_h

#import <Foundation/Foundation.h>

@interface MIPSDKWrapper : NSObject

+ (instancetype)sharedInstance;

- (void)initializeSDKWithAppInfo:(NSDictionary *)appInfo
                      completion:(void (^)(BOOL success, NSError *error))completion;

- (void)cleanupSDK;

- (void)applyProtectionToFile:(NSString *)filePath
                   labelId:(NSString *)labelId
                completion:(void (^)(BOOL success, NSError *error))completion;

- (void)getLabelForFile:(NSString *)filePath
             completion:(void (^)(NSString *labelId, NSError *error))completion;

- (void)listAvailableLabelsWithCompletion:(void (^)(NSArray<NSDictionary *> *labels, NSError *error))completion;

@end

#endif
