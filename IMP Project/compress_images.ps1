# PowerShell Script to Compress Images
# Uses System.Drawing to resize and compress JPEGs

Add-Type -AssemblyName System.Drawing

$sourceDir = "c:\Users\2024\Desktop\IMP Project\assets\images\screenshots"
$quality = 70 # JPEG Quality (0-100)
$maxWidth = 1000 # Max width in pixels

# Get all jpg/jpeg images recursively
$images = Get-ChildItem -Path $sourceDir -Recurse -Include *.jpg, *.jpeg

foreach ($img in $images) {
    Write-Host "Processing $($img.Name)..."
    
    try {
        $originalImage = [System.Drawing.Image]::FromFile($img.FullName)
        
        # Calculate new dimensions
        $newWidth = $originalImage.Width
        $newHeight = $originalImage.Height
        
        if ($originalImage.Width -gt $maxWidth) {
            $newWidth = $maxWidth
            $newHeight = [Math]::Round(($originalImage.Height / $originalImage.Width) * $maxWidth)
        }
        
        # Create new bitmap
        $newImage = new-object System.Drawing.Bitmap $newWidth, $newHeight
        $graphics = [System.Drawing.Graphics]::FromImage($newImage)
        
        # High quality settings
        $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
        $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        
        # Draw resized image
        $graphics.DrawImage($originalImage, 0, 0, $newWidth, $newHeight)
        
        # Encoder parameters for quality
        $encoder = [System.Drawing.Imaging.Encoder]::Quality
        $encoderParams = new-object System.Drawing.Imaging.EncoderParameters(1)
        $encoderParams.Param[0] = new-object System.Drawing.Imaging.EncoderParameter($encoder, $quality)
        
        # Get JPEG codec
        $jpegCodec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/jpeg" }
        
        # Save to temp file to avoid locking issues
        $tempFile = $img.FullName + ".tmp"
        $newImage.Save($tempFile, $jpegCodec, $encoderParams)
        
        # Clean up
        $originalImage.Dispose()
        $newImage.Dispose()
        $graphics.Dispose()
        
        # Replace original
        Remove-Item $img.FullName -Force
        Rename-Item $tempFile $img.Name -Force
        
        Write-Host "Compressed $($img.Name)" -ForegroundColor Green
    }
    catch {
        Write-Host "Error processing $($img.Name): $_" -ForegroundColor Red
        if ($originalImage) { $originalImage.Dispose() }
        if ($newImage) { $newImage.Dispose() }
        if ($graphics) { $graphics.Dispose() }
    }
}

Write-Host "All done! Refresh your site."
