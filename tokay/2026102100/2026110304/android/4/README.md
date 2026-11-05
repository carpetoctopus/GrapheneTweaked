# Dev notes
Boot animation is handled by BootAnimation.cpp.

There are two different methods used to play a boot animation:
    - The 'android' method, which displays a shiny android logo
    - The 'movie' method, which displays an animation

The 'movie' method plays the boot animation contained in the zip file named either 'bootanimation.zip' or 'bootanimation-dark.zip'. They are searched for in the following folders:
    - /oem/media/
    - /product/media/
    - /system/media
    - /apex/com.android.bootanimation/etc/

If none is found, the 'android' method is used instead, which makes use of the following files:
    - android-logo-mask.png
    - android-logo-shine.png
    
Thus, in order to use a custom boot animation, there are two methods:
    - Modify android-logo-mask.png and android-logo-shine.png
    - Modify bootanimation.zip

Note that it is also possible to use a custom reboot and shutdown animation.
