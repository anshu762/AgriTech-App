import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sizer/sizer.dart';
import '../core/app_export.dart';

extension ImageTypeExtension on String {
  ImageType get imageType {
    if (startsWith('http') || startsWith('https')) {
      return ImageType.network;
    } else if (endsWith('.svg')) {
      return ImageType.svg;
    } else if (startsWith('file://')) {
      return ImageType.file;
    } else {
      return ImageType.png;
    }
  }
}

enum ImageType { svg, png, network, file, unknown }

class CustomImageWidget extends StatelessWidget {
  const CustomImageWidget({
    Key? key,
    this.imageUrl,
    this.height,
    this.width,
    this.color,
    this.fit,
    this.alignment,
    this.onTap,
    this.radius,
    this.margin,
    this.border,
    this.placeHolder = 'assets/images/no-image.jpg',
    this.errorWidget,
    this.semanticLabel,
    this.useShimmer = true,
    this.enableHeroAnimation = false,
    this.heroTag,
  }) : super(key: key);

  /// [imageUrl] is required parameter for showing image
  final String? imageUrl;

  final double? height;
  final double? width;
  final BoxFit? fit;
  final String placeHolder;
  final Color? color;
  final Alignment? alignment;
  final VoidCallback? onTap;
  final BorderRadius? radius;
  final EdgeInsetsGeometry? margin;
  final BoxBorder? border;

  /// Optional widget to show when the image fails to load
  final Widget? errorWidget;

  /// Semantic label for the image to improve accessibility
  final String? semanticLabel;

  /// Use shimmer effect for loading (default: true)
  final bool useShimmer;

  /// Enable hero animation for image transitions
  final bool enableHeroAnimation;

  /// Hero tag for hero animations
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    return alignment != null
        ? Align(alignment: alignment!, child: _buildWidget(context))
        : _buildWidget(context);
  }

  Widget _buildWidget(BuildContext context) {
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: onTap != null
          ? Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: _buildCircleImage(context),
              ),
            )
          : _buildCircleImage(context),
    );
  }

  /// Build the image with border radius
  Widget _buildCircleImage(BuildContext context) {
    Widget imageWidget = _buildImageWithBorder(context);

    if (radius != null) {
      imageWidget = ClipRRect(
        borderRadius: radius ?? BorderRadius.zero,
        child: imageWidget,
      );
    }

    // Wrap with Hero if enabled
    if (enableHeroAnimation && heroTag != null) {
      return Hero(
        tag: heroTag!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  /// Build the image with border and border radius style
  Widget _buildImageWithBorder(BuildContext context) {
    if (border != null) {
      return Container(
        decoration: BoxDecoration(
          border: border,
          borderRadius: radius,
        ),
        child: _buildImageView(context),
      );
    } else {
      return _buildImageView(context);
    }
  }

  Widget _buildImageView(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _buildErrorWidget(context);
    }

    try {
      switch (imageUrl!.imageType) {
        case ImageType.svg:
          return _buildSvgImage();
        case ImageType.file:
          return _buildFileImage();
        case ImageType.network:
          return _buildNetworkImage(context);
        case ImageType.png:
        default:
          return _buildAssetImage();
      }
    } catch (e) {
      return _buildErrorWidget(context);
    }
  }

  /// Build SVG image
  Widget _buildSvgImage() {
    return SizedBox(
      height: height,
      width: width,
      child: SvgPicture.asset(
        imageUrl!,
        height: height,
        width: width,
        fit: fit ?? BoxFit.contain,
        colorFilter: color != null
            ? ColorFilter.mode(color!, BlendMode.srcIn)
            : null,
        placeholderBuilder: (context) => _buildShimmerPlaceholder(),
        semanticsLabel: semanticLabel,
      ),
    );
  }

  /// Build file image
  Widget _buildFileImage() {
    return Image.file(
      File(imageUrl!),
      height: height,
      width: width,
      fit: fit ?? BoxFit.cover,
      color: color,
      semanticLabel: semanticLabel,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
          child: child,
        );
      },
      errorBuilder: (context, error, stackTrace) => _buildErrorWidget(context),
    );
  }

  /// Build network image with caching
  Widget _buildNetworkImage(BuildContext context) {
    return CachedNetworkImage(
      height: height,
      width: width,
      fit: fit ?? BoxFit.cover,
      imageUrl: imageUrl!,
      color: color,
      placeholder: (context, url) => useShimmer
          ? _buildShimmerPlaceholder()
          : _buildProgressPlaceholder(),
      errorWidget: (context, url, error) => _buildErrorWidget(context),
      fadeInDuration: Duration(milliseconds: 300),
      fadeOutDuration: Duration(milliseconds: 200),
      imageBuilder: (context, imageProvider) => Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: imageProvider,
            fit: fit ?? BoxFit.cover,
          ),
        ),
      ),
    );
  }

  /// Build asset image
  Widget _buildAssetImage() {
    return Image.asset(
      imageUrl!,
      height: height,
      width: width,
      fit: fit ?? BoxFit.cover,
      color: color,
      semanticLabel: semanticLabel,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
          child: child,
        );
      },
      errorBuilder: (context, error, stackTrace) => _buildErrorWidget(context),
    );
  }

  /// Build shimmer loading placeholder
  Widget _buildShimmerPlaceholder() {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: radius,
      ),
      child: Stack(
        children: [
          // Animated shimmer effect
          TweenAnimationBuilder<double>(
            tween: Tween(begin: -1.0, end: 2.0),
            duration: Duration(milliseconds: 1500),
            builder: (context, value, child) {
              return ShaderMask(
                blendMode: BlendMode.srcATop,
                shaderCallback: (bounds) {
                  return LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.grey[300]!,
                      Colors.grey[100]!,
                      Colors.grey[300]!,
                    ],
                    stops: [
                      value - 0.3,
                      value,
                      value + 0.3,
                    ],
                  ).createShader(bounds);
                },
                child: Container(
                  color: Colors.white,
                ),
              );
            },
            onEnd: () {
              // Loop the animation
            },
          ),
          // Loading icon
          Center(
            child: Icon(
              Icons.image_outlined,
              size: (height != null && height! < 100) ? 24 : 48,
              color: Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }

  /// Build progress indicator placeholder
  Widget _buildProgressPlaceholder() {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: radius,
      ),
      child: Center(
        child: SizedBox(
          width: 30,
          height: 30,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation<Color>(
              Colors.grey[400]!,
            ),
          ),
        ),
      ),
    );
  }

  /// Build error widget
  Widget _buildErrorWidget(BuildContext context) {
    if (errorWidget != null) {
      return errorWidget!;
    }

    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: radius,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.broken_image_outlined,
            size: (height != null && height! < 100) ? 32 : 48,
            color: Colors.grey[400],
          ),
          if (height == null || height! >= 80) ...[
            SizedBox(height: 1.h),
            Text(
              'Image not available',
              style: TextStyle(
                fontSize: 10.sp,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
