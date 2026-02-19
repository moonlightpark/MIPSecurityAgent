#import "MIPBridge.h"
#import <string>
#import <memory>

@interface MIPSDKWrapper ()
@property (nonatomic, assign) BOOL isInitialized;
@end

@implementation MIPSDKWrapper

+ (instancetype)sharedInstance {
    static MIPSDKWrapper *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[MIPSDKWrapper alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _isInitialized = NO;
    }
    return self;
}

- (void)initializeSDKWithAppInfo:(NSDictionary *)appInfo
                      completion:(void (^)(BOOL success, NSError *error))completion {
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        @try {
            NSString *clientId = appInfo[@"clientId"];
            NSString *tenantId = appInfo[@"tenantId"];
            NSString *appName = appInfo[@"appName"];
            NSString *appVersion = appInfo[@"appVersion"];
            
            if (!clientId || !tenantId || !appName || !appVersion) {
                NSError *error = [NSError errorWithDomain:@"MIPSDKWrapper"
                                                    code:1001
                                                userInfo:@{NSLocalizedDescriptionKey: @"필수 앱 정보가 누락되었습니다."}];
                dispatch_async(dispatch_get_main_queue(), ^{
                    completion(NO, error);
                });
                return;
            }
            
            self.isInitialized = YES;
            
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(YES, nil);
            });
            
        } @catch (NSException *exception) {
            NSError *error = [NSError errorWithDomain:@"MIPSDKWrapper"
                                                code:1002
                                            userInfo:@{NSLocalizedDescriptionKey: exception.reason ?: @"SDK 초기화 중 예외 발생"}];
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(NO, error);
            });
        }
    });
}

- (void)cleanupSDK {
    if (self.isInitialized) {
        self.isInitialized = NO;
    }
}

- (void)applyProtectionToFile:(NSString *)filePath
                   labelId:(NSString *)labelId
                completion:(void (^)(BOOL success, NSError *error))completion {
    if (!self.isInitialized) {
        NSError *error = [NSError errorWithDomain:@"MIPSDKWrapper"
                                            code:2001
                                        userInfo:@{NSLocalizedDescriptionKey: @"SDK가 초기화되지 않았습니다."}];
        completion(NO, error);
        return;
    }
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        @try {
            BOOL fileExists = [[NSFileManager defaultManager] fileExistsAtPath:filePath];
            if (!fileExists) {
                NSError *error = [NSError errorWithDomain:@"MIPSDKWrapper"
                                                    code:2002
                                                userInfo:@{NSLocalizedDescriptionKey: @"파일을 찾을 수 없습니다."}];
                dispatch_async(dispatch_get_main_queue(), ^{
                    completion(NO, error);
                });
                return;
            }
            
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(YES, nil);
            });
            
        } @catch (NSException *exception) {
            NSError *error = [NSError errorWithDomain:@"MIPSDKWrapper"
                                                code:2003
                                            userInfo:@{NSLocalizedDescriptionKey: exception.reason ?: @"보호 적용 중 예외 발생"}];
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(NO, error);
            });
        }
    });
}

- (void)getLabelForFile:(NSString *)filePath
             completion:(void (^)(NSString *labelId, NSError *error))completion {
    if (!self.isInitialized) {
        NSError *error = [NSError errorWithDomain:@"MIPSDKWrapper"
                                            code:3001
                                        userInfo:@{NSLocalizedDescriptionKey: @"SDK가 초기화되지 않았습니다."}];
        completion(nil, error);
        return;
    }
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        @try {
            BOOL fileExists = [[NSFileManager defaultManager] fileExistsAtPath:filePath];
            if (!fileExists) {
                NSError *error = [NSError errorWithDomain:@"MIPSDKWrapper"
                                                    code:3002
                                                userInfo:@{NSLocalizedDescriptionKey: @"파일을 찾을 수 없습니다."}];
                dispatch_async(dispatch_get_main_queue(), ^{
                    completion(nil, error);
                });
                return;
            }
            
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(@"General", nil);
            });
            
        } @catch (NSException *exception) {
            NSError *error = [NSError errorWithDomain:@"MIPSDKWrapper"
                                                code:3003
                                            userInfo:@{NSLocalizedDescriptionKey: exception.reason ?: @"레이블 조회 중 예외 발생"}];
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(nil, error);
            });
        }
    });
}

- (void)listAvailableLabelsWithCompletion:(void (^)(NSArray<NSDictionary *> *labels, NSError *error))completion {
    if (!self.isInitialized) {
        NSError *error = [NSError errorWithDomain:@"MIPSDKWrapper"
                                            code:4001
                                        userInfo:@{NSLocalizedDescriptionKey: @"SDK가 초기화되지 않았습니다."}];
        completion(nil, error);
        return;
    }
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        @try {
            NSArray *labels = @[
                @{@"id": @"General", @"name": @"일반", @"description": @"일반 문서"},
                @{@"id": @"Confidential", @"name": @"기밀", @"description": @"기밀 문서"},
                @{@"id": @"HighlyConfidential", @"name": @"극비", @"description": @"극비 문서"}
            ];
            
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(labels, nil);
            });
            
        } @catch (NSException *exception) {
            NSError *error = [NSError errorWithDomain:@"MIPSDKWrapper"
                                                code:4002
                                            userInfo:@{NSLocalizedDescriptionKey: exception.reason ?: @"레이블 목록 조회 중 예외 발생"}];
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(nil, error);
            });
        }
    });
}

@end
