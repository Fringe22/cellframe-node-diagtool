# Packaging configuration for Cellframe Node Diagtool
# This file configures CPack for creating platform-specific packages

message(STATUS "=== PACKAGING CONFIGURATION STARTED ===")
include(InstallRequiredSystemLibraries)

# Basic package information
set(CPACK_PACKAGE_NAME "cellframe-diagtool")
set(CPACK_PROJECT_NAME "cellframe-diagtool")  # Required by CPack
set(CPACK_PACKAGE_VENDOR "Demlabs")
set(CPACK_PACKAGE_DESCRIPTION_SUMMARY "Cellframe Node Diagnostic Tool")
set(CPACK_PACKAGE_DESCRIPTION "A diagnostic and monitoring tool for Cellframe Node that collects system information, monitors node processes, and sends telemetry data. Requires cellframe-node to be installed.")
set(CPACK_PACKAGE_VERSION_MAJOR ${PROJECT_VERSION_MAJOR})
set(CPACK_PACKAGE_VERSION_MINOR ${PROJECT_VERSION_MINOR})
set(CPACK_PACKAGE_VERSION_PATCH ${PROJECT_VERSION_PATCH})
set(CPACK_PACKAGE_VERSION ${PROJECT_VERSION})
set(CPACK_PACKAGE_CONTACT "support@demlabs.net")
set(CPACK_PACKAGE_HOMEPAGE_URL "https://cellframe.net")

message(STATUS "CPack package name: ${CPACK_PACKAGE_NAME}")
message(STATUS "CPack package version: ${CPACK_PACKAGE_VERSION}")
message(STATUS "CPack package description: ${CPACK_PACKAGE_DESCRIPTION_SUMMARY}")

# License and readme
set(CPACK_RESOURCE_FILE_LICENSE "${CMAKE_CURRENT_SOURCE_DIR}/LICENSE")
set(CPACK_RESOURCE_FILE_README "${CMAKE_CURRENT_SOURCE_DIR}/README.md")

# Package file name
set(CPACK_PACKAGE_FILE_NAME "${CPACK_PACKAGE_NAME}-${CPACK_PACKAGE_VERSION}-${PLATFORM_NAME}")

# Components
set(CPACK_COMPONENTS_ALL Runtime Configuration Service Documentation)
set(CPACK_COMPONENT_RUNTIME_DISPLAY_NAME "Cellframe Diagtool Executable")
set(CPACK_COMPONENT_RUNTIME_DESCRIPTION "Main executable file")
set(CPACK_COMPONENT_RUNTIME_REQUIRED TRUE)

set(CPACK_COMPONENT_CONFIGURATION_DISPLAY_NAME "Configuration Files")
set(CPACK_COMPONENT_CONFIGURATION_DESCRIPTION "Default configuration files")

set(CPACK_COMPONENT_SERVICE_DISPLAY_NAME "Service Files")
set(CPACK_COMPONENT_SERVICE_DESCRIPTION "System service configuration files")

set(CPACK_COMPONENT_DOCUMENTATION_DISPLAY_NAME "Documentation")
set(CPACK_COMPONENT_DOCUMENTATION_DESCRIPTION "Documentation and license files")

# Platform-specific packaging
if(WIN32)
    # Windows NSIS installer
    set(CPACK_GENERATOR "NSIS;ZIP")
    
    # NSIS doesn't work well with DESTDIR, disable it for Windows
    set(CPACK_SET_DESTDIR FALSE)
    set(CPACK_INSTALL_PREFIX "")
    
    set(CPACK_NSIS_PACKAGE_NAME "Cellframe Diagtool")
    set(CPACK_NSIS_DISPLAY_NAME "Cellframe Node Diagnostic Tool")
    set(CPACK_NSIS_HELP_LINK "https://cellframe.net/support")
    set(CPACK_NSIS_URL_INFO_ABOUT "https://cellframe.net")
    set(CPACK_NSIS_CONTACT "support@demlabs.net")
    set(CPACK_NSIS_MODIFY_PATH ON)
    set(CPACK_NSIS_ENABLE_UNINSTALL_BEFORE_INSTALL ON)
    
    # Request administrator privileges for service installation
    set(CPACK_NSIS_EXECUTABLES_DIRECTORY ".")
    set(CPACK_NSIS_MUI_FINISHPAGE_RUN "cellframe-diagtool.exe")
    
    # Fix installation directory structure
    set(CPACK_NSIS_INSTALL_ROOT "$PROGRAMFILES")
    set(CPACK_PACKAGE_INSTALL_DIRECTORY "Cellframe\\\\Cellframe-node-diagtool")
    
    # Force install all components
    set(CPACK_NSIS_COMPONENT_INSTALL OFF)
    set(CPACK_MONOLITHIC_INSTALL ON)
    
    # Request administrator privileges
    set(CPACK_NSIS_DEFINES "RequestExecutionLevel admin")
    
    # Windows service installation (native NSIS commands)
    set(CPACK_NSIS_EXTRA_INSTALL_COMMANDS "
        DetailPrint 'Installing Windows Service...'
        
        ; Stop existing service if running
        ExecWait 'sc query CellframeDiagtool' \$0
        \${If} \$0 == 0
            DetailPrint 'Stopping existing service...'
            ExecWait 'sc stop CellframeDiagtool'
            Sleep 3000
        \${EndIf}
        
        ; Delete existing service
        ExecWait 'sc delete CellframeDiagtool'
        
        ; Create new service
        DetailPrint 'Creating Windows Service...'
        ExecWait 'sc create CellframeDiagtool binPath= \\\"$INSTDIR\\\\cellframe-diagtool.exe\\\" DisplayName= \\\"Cellframe Node Diagnostic Tool\\\" description= \\\"Diagnostic and monitoring tool for Cellframe Node\\\" start= auto depend= Tcpip/Afd' \$0
        
        \${If} \$0 != 0
            DetailPrint 'Service creation failed with exit code: \$0'
            MessageBox MB_ICONEXCLAMATION|MB_OK 'Warning: Windows Service creation failed. The application is installed but service must be configured manually.'
        \${Else}
            DetailPrint 'Configuring service recovery options...'
            ExecWait 'sc failure CellframeDiagtool reset= 86400 actions= restart/10000/restart/30000/restart/60000'
            ExecWait 'sc config CellframeDiagtool failure= restart'
            
            DetailPrint 'Starting Windows Service...'
            ExecWait 'sc start CellframeDiagtool' \$1
            \${If} \$1 == 0
                DetailPrint 'Windows Service installed and started successfully'
            \${Else}
                DetailPrint 'Service created but failed to start (exit code: \$1)'
                MessageBox MB_ICONINFORMATION|MB_OK 'Service installed successfully but failed to start automatically. You can start it manually from Windows Services (services.msc).'
            \${EndIf}
        \${EndIf}
    ")
    set(CPACK_NSIS_EXTRA_UNINSTALL_COMMANDS "
        DetailPrint 'Removing Windows Service...'
        ExecWait 'sc stop CellframeDiagtool'
        Sleep 2000
        ExecWait 'sc delete CellframeDiagtool'
        DetailPrint 'Windows Service removed'
    ")
    
    # Dependencies note
    set(CPACK_NSIS_PACKAGE_DESCRIPTION "Requires Cellframe Node to be installed for full functionality")
    
elseif(APPLE)
    # macOS package
    set(CPACK_GENERATOR "productbuild;TGZ")
    set(CPACK_PRODUCTBUILD_PACKAGE_NAME "Cellframe Diagtool")
    set(CPACK_PRODUCTBUILD_IDENTITY_NAME "Developer ID Installer: Demlabs")
    
    # macOS specific settings
    set(CPACK_PACKAGE_RELOCATABLE FALSE)
    set(CPACK_SET_DESTDIR TRUE)
    
else()
    # Linux packages
    set(CPACK_GENERATOR "DEB;RPM;TGZ")
    
    # Linux uses DESTDIR mode for better compatibility
    set(CPACK_SET_DESTDIR TRUE)
    set(CPACK_INSTALL_PREFIX "/usr")
    set(CPACK_PACKAGING_INSTALL_PREFIX "/usr")
    
    # Debian package configuration
    set(CPACK_DEBIAN_PACKAGE_MAINTAINER "Demlabs <support@demlabs.net>")
    set(CPACK_DEBIAN_PACKAGE_SECTION "utils")
    set(CPACK_DEBIAN_PACKAGE_PRIORITY "optional")
    set(CPACK_DEBIAN_PACKAGE_DEPENDS "libqt5core5a (>= 5.15), libqt5network5 (>= 5.15), cellframe-node (>= 1.0.0)")
    set(CPACK_DEBIAN_PACKAGE_SUGGESTS "systemd")
    set(CPACK_DEBIAN_PACKAGE_HOMEPAGE "https://cellframe.net")
    
    # Post-install scripts for systemd service
    set(CPACK_DEBIAN_PACKAGE_CONTROL_EXTRA 
        "${CMAKE_CURRENT_SOURCE_DIR}/packaging/linux/postinst;${CMAKE_CURRENT_SOURCE_DIR}/packaging/linux/prerm")
    
    # RPM package configuration
    set(CPACK_RPM_PACKAGE_GROUP "Applications/System")
    set(CPACK_RPM_PACKAGE_LICENSE "GPL-3.0")
    set(CPACK_RPM_PACKAGE_URL "https://cellframe.net")
    set(CPACK_RPM_PACKAGE_REQUIRES "qt5-qtbase >= 5.15, qt5-qtbase-network >= 5.15")
    set(CPACK_RPM_PACKAGE_SUGGESTS "cellframe-node")
    
    # RPM post-install scripts
    set(CPACK_RPM_POST_INSTALL_SCRIPT_FILE "${CMAKE_CURRENT_SOURCE_DIR}/packaging/linux/rpm-postinst.sh")
    set(CPACK_RPM_PRE_UNINSTALL_SCRIPT_FILE "${CMAKE_CURRENT_SOURCE_DIR}/packaging/linux/rpm-prerm.sh")
    
endif()

# Source package
set(CPACK_SOURCE_GENERATOR "TGZ;ZIP")
set(CPACK_SOURCE_IGNORE_FILES
    "/\\\\.git/"
    "/\\\\.gitignore"
    "/build/"
    "/\\\\.vscode/"
    "/\\\\.idea/"
    "\\\\.DS_Store"
    ".*~$"
)

message(STATUS "=== CALLING include(CPack) ===")
include(CPack)
message(STATUS "=== PACKAGING CONFIGURATION COMPLETED ===")
message(STATUS "CPACK_PACKAGE_NAME: ${CPACK_PACKAGE_NAME}")
message(STATUS "CPACK_PACKAGE_VERSION: ${CPACK_PACKAGE_VERSION}")
