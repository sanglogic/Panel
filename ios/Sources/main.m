#import <UIKit/UIKit.h>
#import <dlfcn.h>

// ĐỔI LINK NÀY THÀNH USER/REPO CỦA BẠN
static NSString *const kKeyJsonURL = @"https://raw.githubusercontent.com/YOUR_GITHUB_USER/YOUR_REPO/main/web/keyadd.json";

@interface MainPanelViewController : UIViewController
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) NSMutableArray<NSValue *> *loadedHandles;
@end

@implementation MainPanelViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.06 green:0.08 blue:0.11 alpha:1.0];
    self.loadedHandles = [NSMutableArray array];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(20, 70, self.view.bounds.size.width - 40, 36)];
    title.text = @"PANEL ADDICTIVE - MAIN";
    title.textColor = [UIColor systemBlueColor];
    title.font = [UIFont boldSystemFontOfSize:22];
    title.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:title];

    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(20, 130, self.view.bounds.size.width - 40, 70)];
    card.backgroundColor = [UIColor colorWithRed:0.11 green:0.14 blue:0.19 alpha:1.0];
    card.layer.cornerRadius = 12;
    [self.view addSubview:card];

    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 20, 180, 30)];
    lbl.text = @"ficelock";
    lbl.textColor = [UIColor whiteColor];
    lbl.font = [UIFont boldSystemFontOfSize:18];
    [card addSubview:lbl];

    UISwitch *toggle = [[UISwitch alloc] initWithFrame:CGRectMake(card.bounds.size.width - 68, 19, 51, 31)];
    [toggle addTarget:self action:@selector(onFicelockChanged:) forControlEvents:UIControlEventValueChanged];
    [card addSubview:toggle];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 220, self.view.bounds.size.width - 40, 120)];
    self.statusLabel.textColor = [UIColor lightGrayColor];
    self.statusLabel.font = [UIFont systemFontOfSize:13];
    self.statusLabel.numberOfLines = 0;
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.text = @"Trạng thái ficelock: TẮT";
    [self.view addSubview:self.statusLabel];
}

- (void)onFicelockChanged:(UISwitch *)sender {
    NSArray<NSString *> *dylibs = @[
        @"duyphapios.dylib",
        @"duyphapios1.dylib",
        @"duyphapios2.dylib",
        @"duyphapios3.dylib",
        @"duyphapios4.dylib",
        @"duyphapios5.dylib",
        @"duyphapios6.dylib"
    ];
    NSString *frameworksDir = [[NSBundle mainBundle] privateFrameworksPath];

    if (sender.isOn) {
        [self.loadedHandles removeAllObjects];
        NSInteger loadedCount = 0;
        for (NSString *name in dylibs) {
            NSString *fullPath = [frameworksDir stringByAppendingPathComponent:name];
            void *handle = dlopen([fullPath UTF8String], RTLD_NOW);
            if (handle != NULL) {
                [self.loadedHandles addObject:[NSValue valueWithPointer:handle]];
                loadedCount++;
            }
        }
        self.statusLabel.textColor = [UIColor systemGreenColor];
        self.statusLabel.text = [NSString stringWithFormat:@"ficelock: BẬT\nĐã chạy %ld/%lu dylib trong Frameworks", (long)loadedCount, (unsigned long)dylibs.count];
    } else {
        for (NSValue *val in self.loadedHandles) {
            void *handle = [val pointerValue];
            if (handle != NULL) {
                dlclose(handle);
            }
        }
        [self.loadedHandles removeAllObjects];
        self.statusLabel.textColor = [UIColor systemRedColor];
        self.statusLabel.text = @"ficelock: ĐÃ TẮT (Đã dừng toàn bộ dylib)";
    }
}

@end

@interface LoginViewController : UIViewController
@property (nonatomic, strong) UITextField *keyField;
@property (nonatomic, strong) UILabel *msgLabel;
@end

@implementation LoginViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.05 green:0.07 blue:0.09 alpha:1.0];

    UILabel *header = [[UILabel alloc] initWithFrame:CGRectMake(20, 100, self.view.bounds.size.width - 40, 36)];
    header.text = @"NHẬP KEY PANEL ADDICTIVE";
    header.textColor = [UIColor whiteColor];
    header.font = [UIFont boldSystemFontOfSize:20];
    header.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:header];

    self.keyField = [[UITextField alloc] initWithFrame:CGRectMake(30, 160, self.view.bounds.size.width - 60, 44)];
    self.keyField.placeholder = @"Nhập key của bạn...";
    self.keyField.backgroundColor = [UIColor colorWithRed:0.12 green:0.15 blue:0.20 alpha:1.0];
    self.keyField.textColor = [UIColor whiteColor];
    self.keyField.borderStyle = UITextBorderStyleRoundedRect;
    self.keyField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    [self.view addSubview:self.keyField];

    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.frame = CGRectMake(30, 220, self.view.bounds.size.width - 60, 46);
    btn.backgroundColor = [UIColor systemBlueColor];
    [btn setTitle:@"Xác nhận key" forState:UIControlStateNormal];
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    btn.layer.cornerRadius = 10;
    [btn addTarget:self action:@selector(verifyKey) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:btn];

    self.msgLabel = [[UILabel alloc] initWithFrame:CGRectMake(30, 280, self.view.bounds.size.width - 60, 60)];
    self.msgLabel.textColor = [UIColor systemYellowColor];
    self.msgLabel.font = [UIFont systemFontOfSize:14];
    self.msgLabel.numberOfLines = 0;
    self.msgLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:self.msgLabel];
}

- (void)verifyKey {
    NSString *inputKey = [self.keyField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (inputKey.length == 0) {
        self.msgLabel.text = @"Vui lòng nhập key!";
        return;
    }
    self.msgLabel.text = @"Đang kiểm tra keyadd.json...";

    NSURL *url = [NSURL URLWithString:kKeyJsonURL];
    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error || !data) {
                self.msgLabel.text = @"Lỗi kết nối tới keyadd.json!";
                return;
            }
            NSDictionary *root = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            NSDictionary *keys = root[@"keys"];
            BOOL valid = NO;

            for (NSString *k in keys) {
                NSDictionary *item = keys[k];
                NSString *keynew = item[@"keynew"];
                NSString *devicetd = [NSString stringWithFormat:@"%@", item[@"devicetd"]];
                NSString *timelmt = item[@"timelmt"];
                NSString *trangthai = item[@"trangthai"];

                if ([keynew isEqualToString:inputKey] &&
                    devicetd.length > 0 &&
                    timelmt.length > 0 &&
                    [trangthai isEqualToString:@"on"]) {
                    valid = YES;
                    break;
                }
            }

            if (valid) {
                MainPanelViewController *mainVC = [[MainPanelViewController alloc] init];
                mainVC.modalPresentationStyle = UIModalPresentationFullScreen;
                [self presentViewController:mainVC animated:YES completion:nil];
            } else {
                self.msgLabel.textColor = [UIColor systemRedColor];
                self.msgLabel.text = @"Key không hợp lệ hoặc đã bị tắt (off)!";
            }
        });
    }];
    [task resume];
}

@end

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (strong, nonatomic) UIWindow *window;
@end

@implementation AppDelegate
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.rootViewController = [[LoginViewController alloc] init];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([AppDelegate class]));
    }
}
