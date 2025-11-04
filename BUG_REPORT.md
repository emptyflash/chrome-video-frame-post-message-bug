# Chrome Bug Report: VideoFrame Transfer Fails in Cross-Origin Isolated Iframes

## Summary
VideoFrame objects cannot be transferred between cross-origin isolated iframes using `postMessage`, despite the environment being properly configured for cross-origin isolation.

## Environment
- **Chrome Version**: 141.0.7390.122
- **Platform**: Linux
- **Cross-Origin Isolation**: Enabled (COOP: same-origin, COEP: require-corp)

## Steps to Reproduce
1. Set up two servers with cross-origin isolation headers:
   - Parent: `https://parent.ngrok.io` (COOP: same-origin, COEP: require-corp)
   - Child: `https://child.ngrok.io` (COOP: same-origin, COEP: require-corp, CORP: cross-origin)

2. In parent page, create iframe pointing to child:
   ```javascript
   const iframe = document.createElement("iframe");
   iframe.src = 'https://child.ngrok.io/child.html';
   document.body.appendChild(iframe);
   ```

3. In child page, capture VideoFrame from canvas and send to parent:
   ```javascript
   const stream = canvas.captureStream(60);
   const tracks = stream.getVideoTracks();
   const processor = new MediaStreamTrackProcessor(tracks[0]);
   const reader = processor.readable.getReader();

   // Read frames and send to parent
   const { done, value } = await reader.read();
   parent.postMessage({ frame: value }, '*', [value]);
   ```

4. In parent page, listen for frames:
   ```javascript
   window.addEventListener("message", function (e) {
       const frame = e.data.frame;
       ctx.drawImage(frame, 0, 0); // Never executes
   });
   ```

## Expected Behavior
- VideoFrame should be successfully transferred from child iframe to parent
- Parent should receive the VideoFrame and be able to draw it to canvas

## Actual Behavior
- No VideoFrames are received by the parent
- No error messages are displayed in console
- The transfer silently fails

## Important Notes
- ✅ VideoFrame creation works in cross-origin isolated context
- ✅ VideoFrame transfer works in same-origin contexts (MessageChannel, Worker, BroadcastChannel)
- ✅ Cross-origin communication works for simple data types
- ✅ Cross-origin isolation is properly configured and active
- ❌ VideoFrame transfer specifically fails between cross-origin isolated iframes

## Test URLs
- **Reproduction**: `https://parent.ngrok.io/parent.html`
- **Comprehensive Test**: `https://parent.ngrok.io/comprehensive_test.html`
- **Transfer Test**: `https://parent.ngrok.io/transfer_test.html`

## Workarounds
None currently identified. The issue prevents real-time video processing in cross-origin isolated web applications.

## Impact
This prevents development of secure, cross-origin isolated web applications that need to process video frames across iframe boundaries, such as video editors, real-time filters, or video conferencing applications.

