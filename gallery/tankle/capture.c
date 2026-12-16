#include <moonbit.h>

#ifdef __APPLE__
#import <AppKit/AppKit.h>
#import <Metal/Metal.h>
#include <unistd.h>

static id<MTLDevice> capture_device;
// A marker on Sokol's queue includes the last frames still in flight.
MOONBIT_FFI_EXPORT int32_t tankle_finish(void *commands) {
    id<MTLCommandQueue> queue = (__bridge id<MTLCommandQueue>)commands;
    id<MTLCommandBuffer> marker = [queue commandBuffer];
    [marker commit];
    [marker waitUntilCompleted];
    return marker.status == MTLCommandBufferStatusCompleted;
}

MOONBIT_FFI_EXPORT void *tankle_device(void) {
    capture_device = MTLCreateSystemDefaultDevice();
    return (__bridge void *)capture_device;
}

// Read back the game's own composited render target, never the desktop.
MOONBIT_FFI_EXPORT int32_t tankle_frame(void *texture, void *commands, const char *path) {
    @autoreleasepool {
        id<MTLTexture> image = (__bridge id<MTLTexture>)texture;
        id<MTLCommandQueue> queue = (__bridge id<MTLCommandQueue>)commands;
        NSUInteger w = image.width, h = image.height, stride = w * 4;
        static id<MTLBuffer> pixels;
        if (pixels.length != h*stride)
            pixels = [queue.device newBufferWithLength:h*stride options:MTLResourceStorageModeShared];
        id<MTLCommandBuffer> cmd = [queue commandBuffer];
        id<MTLBlitCommandEncoder> blit = [cmd blitCommandEncoder];
        [blit copyFromTexture:image sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0,0,0)
            sourceSize:MTLSizeMake(w,h,1) toBuffer:pixels destinationOffset:0
            destinationBytesPerRow:stride destinationBytesPerImage:h*stride];
        [blit endEncoding];
        [cmd commit];
        [cmd waitUntilCompleted];
        if (cmd.status != MTLCommandBufferStatusCompleted) return 0;
        unsigned char *data = pixels.contents;
        if (!path[0]) return !isatty(STDOUT_FILENO) && fwrite(data, stride, h, stdout) == h;
        for (NSUInteger i = 3; i < h*stride; i += 4) data[i] = 255;
        NSBitmapImageRep *frame = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:&data
            pixelsWide:w pixelsHigh:h bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO
            colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:stride bitsPerPixel:32];
        NSData *png = [frame representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
        return [png writeToFile:[NSString stringWithUTF8String:path] atomically:YES];
    }
}
#else
void *tankle_device(void) { return NULL; }
int32_t tankle_finish(void *commands) { return 0; }
int32_t tankle_frame(void *texture, void *commands, const char *path) { return 0; }
#endif

#include <stdio.h>
#include <string.h>

MOONBIT_FFI_EXPORT moonbit_bytes_t tankle_input(int32_t tick) {
    char row[1024];
    fprintf(stderr, "frame %d\n", tick);
    if (!fgets(row, sizeof row, stdin)) return moonbit_make_bytes(0, 0);
    int n = (int)strlen(row);
    moonbit_bytes_t bytes = moonbit_make_bytes(n, 0);
    memcpy(bytes, row, n);
    return bytes;
}

MOONBIT_FFI_EXPORT void tankle_draw(void (*invoke)(void *), void *frame) {
#ifdef __APPLE__
    @autoreleasepool { invoke(frame); }
#else
    invoke(frame);
#endif
}

static FILE *pcm;
MOONBIT_FFI_EXPORT int32_t tankle_open_pcm(const char *path) {
    pcm = fopen(path, "wb");
    return pcm != NULL;
}
MOONBIT_FFI_EXPORT int32_t tankle_pcm(moonbit_bytes_t data) {
    size_t bytes = Moonbit_array_length(data);
    return fwrite(data, 1, bytes, pcm) == bytes;
}
MOONBIT_FFI_EXPORT int32_t tankle_close_pcm(void) {
    return fclose(pcm) == 0;
}
