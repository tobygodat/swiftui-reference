#import <Foundation/Foundation.h>

extern void recorder_start(void);

__attribute__((constructor)) static void start(void) {
    NSString *path = [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/printed.txt"];
    freopen(path.fileSystemRepresentation, "w", stdout);
    setvbuf(stdout, NULL, _IONBF, 0);
    dispatch_async(dispatch_get_main_queue(), ^{ recorder_start(); });
}
