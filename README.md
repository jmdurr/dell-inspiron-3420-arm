# Dell Inspiron 3420 Arm Linux Support

## Goal: 
Enough support for the sc8180xp qualcomm gen2 SOC in the dell inspiron 3420 to 
be a daily driver.

Currently working with kernel 7.3.8

Patches matching prior kernel versions are marked with respective tags

### Status:
 - [x] keyboard
 - [x] usb
    - [ ] usb superspeed
 - [x] touchpad
 - [x] power monitor
 - [x] sleep state
    - [ ] actual sleep and hibernate
 - [x] wifi
 - [x] internal disk
 - [x] rtc support
 - [x] efi boot loader install
 - [x] graphics acceleration
 - [ ] lid switch
 - [x] power off
 - [x] Bluetooth
 - [x] Audio
   - [x] Headphone jack & audio
   - [ ] Microphone
 - [ ] Camera
 - [ ] Special keys
 - [x] cpu freq scaling

### General TODO: 
 - [x] create patch instead of full module sources
 - [x] remove debug logging from kernel modules
 - [ ] cleanup dts
 - [x] revisit kernel changes to ensure they are still needed, especially preventing QMI suspension
 - [ ] write comprehensive setup guide


## Oddities

### Bluetooth
The bluetooth device uses an address that is supposed to be read from efi or a special qcom
HD partition. There are some upstream changes coming that will hopefully expose the data
but in the meantime, I used a default BT address which can be changed in the DTS

Bluetooth uses eGPIO for bluetooth GPIO 170, I am not sure if sc8180x also supports eGPIO or 
if this is a SC8180xp specific implementation.

There is a reversion of a prior fix for bluetooth enable ordering where RX happens before 
enable. The prior fix was to prevent races but it seems the dell needs the enable to happen
first. There should be a broader review of race prevention without reversing the order.

### Sound
This patch also applies part of this patch 
    Message-Id: <20261126-qcom-soundwire-fixes-v2-1-07075d571c6c@gmail.com>
and this patch in full
    https://lkml.iu.edu/2611.3/14293.html

### phy-qcom-qmp-pcie
For pcie to work, this module needs to have skip_init = 1 set in pcie_init function, perhaps there is a 
nocsr register that needs to be added but it does not exist in the base sc8180x.dtsi / dt-bindings

### gpu A680
there is a hack in the kernel to set msm address boundaries to 64k, AI arrived at this solution for myself
but we also noticed a report on the kernel mailing list of the same issue. The kernel maintainers recommended
sending this to mesa. I spent many days digging through mesa and testing race conditions / memory accesses
and was unable to find anything myself, so I am sticking with the 64k change for now.

Currently this also requires the msm boot param listed below

### Speakers
Working, uses similar fixes as for headphones, and a few codec / driver changes

### Headphones
The dell uses a rising edge signal to time writes to the sound system. Changing this signal causes
the drivers to sometimes move to the next cell in the ring buffer before writing to the previous
which causes a crash. For now, there is an attempt to retry instead of moving on which fixes the issue

In addition, unplugging headphones can cause double cleanup of some resources which is also fixed.

### shutdown
the dell efi firmware seems to want to reboot instead of shutting down. There is a kernel hack to 
avoid using efi shutdown to enable real shutdown to work.


## Steps:
- git apply each of the patches in order from the kernel-patches directory
   to the linux kernel source
- use kernel config or adjust accordingly
- Build kernel and setup boot config
- Add kernel params to boot kernel line
```
msm.separate_gpu_kms=1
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

Copy the alsa directory to /usr/share/ to enable pulseaudio startup
```
cp -r ./alsa /usr/share/
mkdir -p /usr/share/alsa/ucm2/Qualcomm/Dell-3420
ln -s /usr/share/alsa/ucm2/Qualcomm/Dell-3420/Dell-3420.conf /usr/share/alsa/ucm2/conf.d/sdm845/DellInc.-Inspiron143420-2.1.conf
```
### NOTES
There is a ton of diagnostic messaging included around audio, to be removed in the future.

Before building kernel on fedora, work around some selinux issues, return them to normal post build and install
```
sudo setenforce 0 
sudo sysctl -w crypto.af_alg_restrict=0
fedpkg --release rawhide local 
```

