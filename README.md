## Dell Inspiron 3420 Arm Linux Support

### Goal: 
Enough support for the sc8180xp qualcomm gen2 SOC in the dell inspiron 3420 to 
be a daily driver.

Tested with Fedora 46 rawhide kernel 7.3 live usb and internal SSD installation. 
Also works with Slackware current kernel 7.2.15

### ODDITIES
phy-qcom-qmp-pcie
For pcie to work, this module needs to have skip_init = 1 set in pcie_init function, perhaps there is a 
nocsr register that needs to be added but it does not exist in the base sc8180x.dtsi / dt-bindings

gpu A680
there is a hack in the kernel to set msm address boundaries to 64k, AI arrived at this solution for myself
but we also noticed a report on the kernel mailing list of the same issue. The kernel maintainers recommended
sending this to mesa. I spent many days digging through mesa and testing race conditions / memory accesses
and was unable to find anything myself, so I am sticking with the 64k change for now.

shutdown
the dell efi firmware seems to want to reboot instead of shutting down. There is a kernel hack to 
avoid using efi shutdown to enable real shutdown to work.


### Steps:
- git apply kernel.patch to kernel source root
- enable SM8150 Graphics Clock Driver - see kernel-local for kernel config options
- Build kernel and setup boot config
- Add kernel params to boot kernel line
```
pd_ignore_unused clk_ignore_unused cpuidle.off=1 systemd.mask=smartd.service
```
- Obtain wifi and adsp firmware from windows install
- add adsp firmware (qcadsp8180.mbn) to initramfs /usr/lib/firmware, otherwise echo start > /sys/class/remoteproc/remoteproc(0|1)/state to start power monitoring after every boot
- wifi firmware
```
sudo install -m 0644 bdwlan.e11
```
- gpu firmware
```
sudo install -Dm644 /mnt/windows/Windows/System32/DriverStore/FileRepository/qcdx8180.inf_arm64_357b8a7f532b07c0/qcdxkmsuc8180.mbn /usr/lib/firmware/qcom/sc8180xp/dell/qcdxkmsuc8180.mbn
```


### Building a Live USB with another linux machine available
- Builder kernel, modules, and dtb files with a cross compiler as needed
- Download and burn your linux distro iso
- Unpack initrd from usb
- copy modules and dtb files
- repack initrd and copy to usb
- Copy kernel image to usb
- Boot and edit grub cmd
    - reference devicetree sc8180xp-dell-inspiron-3420.dtb
    - kernel params pd_ignore_unused clk_ignore_unused cpuidle.off=1 systemd.mask=smartd.service
- install as usual

### Building a slackware kernel
install kernel source
```
slackpkg install kernel-
```

patch kernel
```
cp kernel.patch /usr/src/linux/
cd /usr/src/linux
git apply kernel.patch
some command to set kernel config options as per kernel.local
```
build kernel
```
cd /root
mkdir slackware
cd slackware
rsync something/k
mkdir -p /tmp/kpkg
./arm/build --srcdir /usr/src --pkgstoreoverride /tmp/kpkg --noconfig --nopatches
```
 

### Status:
 [x] keyboard
 [x] usb
 [x] touchpad
 [x] power monitor
 [x] sleep state
 [x] wifi
 [x] internal disk
 [x] rtc support
 [x] efi boot loader install
 [x] graphics acceleration
 [ ] lid switch
 [x] power off
 [ ] Bluetooth
 [ ] Audio
 [ ] Camera
 [ ] Microphone
 [ ] Special keys
 [x] cpu freq scaling

### General TODO: 
 [x] create patch instead of full module sources
 [x] remove debug logging from kernel modules
 [ ] cleanup dts
 [ ] write comprehensive setup guide

### NOTES
Before building kernel on fedora, work around some selinux issues, return them to normal post build and install
```
sudo setenforce 0 
sudo sysctl -w crypto.af_alg_restrict=0
fedpkg --release rawhide local 
```



### ERRORS
Oct 16 20:00:01 fedora kernel: qcom-edp-phy aec2a00.phy: error -ENOENT: /soc@0/phy@aec2a00: Failed to get clk index: 0 (aux)
Oct 16 20:00:01 fedora kernel: qcom-edp-phy aec2a00.phy: error -ENOENT: failed to get clocks
Oct 16 20:00:01 fedora kernel: qcom-edp-phy aec2a00.phy: probe with driver qcom-edp-phy failed with error -2

Oct 16 20:00:11 fedora kernel: qcom_q6v5_pas 4080000.remoteproc: unable to resolve memory-region

Oct 16 20:00:11 fedora kernel: aux_bridge.aux_bridge aux_bridge.aux_bridge.0: error -ENODEV: failed to acquire drm_bridge

Oct 16 20:00:13 fedora kernel: synth uevent: /devices/platform/pmic-glink/pmic_glink.power-supply.0/power_supply/qcom-battmgr-ac: failed to send uevent
Oct 16 20:00:13 fedora udevadm[507]: qcom-battmgr-ac: Failed to write 'add' to '/sys/devices/platform/pmic-glink/pmic_glink.power-supply.0/power_supply/qcom-battmgr-ac/uevent': Resource tem>
Oct 16 20:00:13 fedora kernel: power_supply qcom-battmgr-ac: uevent: failed to send synthetic uevent: -11
Oct 16 20:00:13 fedora kernel: synth uevent: /devices/platform/pmic-glink/pmic_glink.power-supply.0/power_supply/qcom-battmgr-bat: failed to send uevent
Oct 16 20:00:13 fedora udevadm[507]: qcom-battmgr-bat: Failed to write 'add' to '/sys/devices/platform/pmic-glink/pmic_glink.power-supply.0/power_supply/qcom-battmgr-bat/uevent': Resource t>
Oct 16 20:00:13 fedora kernel: power_supply qcom-battmgr-bat: uevent: failed to send synthetic uevent: -11
Oct 16 20:00:13 fedora udevadm[507]: qcom-battmgr-usb: Failed to write 'add' to '/sys/devices/platform/pmic-glink/pmic_glink.power-supply.0/power_supply/qcom-battmgr-usb/uevent': Resource t>
Oct 16 20:00:13 fedora kernel: synth uevent: /devices/platform/pmic-glink/pmic_glink.power-supply.0/power_supply/qcom-battmgr-usb: failed to send uevent
Oct 16 20:00:13 fedora udevadm[507]: qcom-battmgr-wls: Failed to write 'add' to '/sys/devices/platform/pmic-glink/pmic_glink.power-supply.0/power_supply/qcom-battmgr-wls/uevent': Resource t>
Oct 16 20:00:13 fedora kernel: power_supply qcom-battmgr-usb: uevent: failed to send synthetic uevent: -11
Oct 16 20:00:13 fedora kernel: synth uevent: /devices/platform/pmic-glink/pmic_glink.power-supply.0/power_supply/qcom-battmgr-wls: failed to send uevent
Oct 16 20:00:13 fedora kernel: power_supply qcom-battmgr-wls: uevent: failed to send synthetic uevent: -11
Oct 16 20:00:14 fedora kernel: BPF: [175549] Invalid name_offset:3350057



### WARNINGS

Oct 16 20:00:01 fedora kernel: qcom-qmp-pcie-phy 1c1c000.phy: supply vdda-phy not found, using dummy regulator
Oct 16 20:00:01 fedora kernel: qcom-qmp-pcie-phy 1c1c000.phy: supply vdda-pll not found, using dummy regulator
Oct 16 20:00:01 fedora kernel: qcom-pcie 1c18000.pcie: supply vdda not found, using dummy regulator
Oct 16 20:00:01 fedora kernel: qcom-pcie 1c18000.pcie: supply vddpe-3v3 not found, using dummy regulator

Oct 16 20:00:01 fedora kernel: i2c_hid_of 0-0005: supply vdd not found, using dummy regulator
Oct 16 20:00:01 fedora kernel: i2c_hid_of 0-002c: supply vdd not found, using dummy regulator
Oct 16 20:00:01 fedora kernel: i2c_hid_of 0-0005: supply vddl not found, using dummy regulator

Oct 16 20:00:01 fedora kernel: clk: Not disabling unused clocks
Oct 16 20:00:01 fedora kernel: PM: genpd: Not disabling unused power domains

Oct 16 20:00:11 fedora kernel: qcom-qmp-combo-phy 88e8000.phy: unable to determine orientation & mode from data-lanes

Oct 16 20:00:17 fedora irqbalance[702]: thermal: failed to receive messages.
Oct 16 20:00:17 fedora irqbalance[702]: Failed to initialize thermal events.

Oct 16 20:00:18 fedora upowerd[715]: no valid voltage value found for device /sys/devices/platform/pmic-glink/pmic_glink.power-supply.0/power_supply/qcom-battmgr-bat, assuming 10V
Oct 16 20:00:18 fedora upowerd[715]: USB power supply /sys/devices/platform/pmic-glink/pmic_glink.power-supply.0/power_supply/qcom-battmgr-usb without usb_type property, please report


