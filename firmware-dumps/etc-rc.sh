#!/bin/sh
#
# Captured verbatim from /etc/rc on a Monsoon HAVA Platinum HD
# (uClinux 2.4.31-uc0, IXP425 ARM, firmware build "Russia-Tomsk" Nov 2 2006, havasrv ver. 0.56.14)
#
# Check reset line and start switch
# bit 0:1(odd)  - normal  start
# bit 0:0(even) - default start
# bit 1:1 - cut start
# bit 1:0 - full start
#
# default is normal/full
#START="normal"
#STARTTYPE="full"

#/usr/sbin/esyslog -d
#/sbin/syslogd

/bin/echo PATH=$PATH
PATH="/usr/local/sbin:$PATH:/tmp:."
export PATH
/bin/echo PATH=$PATH


insmod gpio_drv
insmod led_drv
insmod watchdog_drv


/bin/mount -n -t proc proc /proc
/bin/mount -n -t tmpfs none /tmp

#######################################
# Prepare /var
#######################################
/bin/mkdir /var/empty
/bin/mkdir /var/lock
/bin/mkdir /var/log
/bin/mkdir /var/run
/bin/mkdir /var/tmp
/bin/mkdir /var/etc
mkdir -p /var/lib/misc

#######################################
# Prepare pts
#######################################
/bin/mkdir /tmp/pts
/bin/mount -n -t devpts devpts /tmp/pts

#######################################
# Create empty file sin /tmp for
# corresponding links from /etc
#######################################
/bin/touch /var/etc/resolv.conf

###############################################
# Create /tmd/dev to make runtime device links
###############################################

/bin/mkdir /tmp/dev

RTYPE=`/bin/cat /proc/cmdline|/bin/grep rootfstype`
echo RTYPE="$RTYPE"
/bin/echo "Remount HAVA-server rootfs"

if [ "$RTYPE" != "" ]; then
    R=`echo "$RTYPE"|grep cramfs`
    if [ "$R" != "" ]; then
	RTYPE="CRAMFS"
        /bin/mount -n -o remount,ro /dev/root /
    else
        R=`echo $RTYPE|grep jffs2`
        if [ "$R" != "" ]; then
    	    RTYPE="JFFS2"
    	    /bin/mount -n -o remount,rw /dev/root /
        else
    	    echo "*** UNKNOWN ROOTFS TYPE !!! ***"
    	    RTYPE="UNKNOWN"
        fi
    fi
else
    RTYPE="RAMDISK"
    /bin/mount -n -o remount,rw /dev/root /
fi
/bin/mount


#######################################
# make symbolic links to MTD partitions
#######################################
# $1 device;  $2 c/b;  $3 create/no
check_mtddev()
{
  if [ .$2 != '.c' -a .$2 != '.b' ]; then
    return 2;
  fi
  partition=`/bin/echo $1 | /bin/sed -r -e 's/^[^0-9]*//'`
  if [ -z $partition ]; then
    /bin/echo "Invalid device name: $1"
    return 2;
  fi

  eval /usr/bin/test -$2 $1
  rc=$?

  if [ "$rc" != "0" ]; then
    if [ -z $3 ]; then
      /bin/echo "No such device: $1"
      rc=1;
    else
      if [ .$2 = '.c' ]; then
        major=90
        minor=$(($partition * 2))
      else
        major=31
        minor=$partition
      fi
      /bin/mknod $1 $2 $major $minor
      rc=$?
      if [ "$rc" != "0" ]; then
        /bin/echo "Can't create device: $1 $2 $major $minor"
      fi
    fi
  fi
  return $rc
}



link_mtddev()
{
  dev=`/bin/grep $1 /proc/mtd | /usr/bin/cut -d ' ' -f 1 | /bin/sed -e 's/://'`
  if [ -z $dev ]; then
    return 1;
  fi
  dev='/dev/'$dev
  if [ .$2 = '.block' ]; then
    dev=`/bin/echo $dev | /bin/sed -r -e 's/([0-9]+)$/block\1/'`
    check_mtddev $dev b $3
    if [ "$?" != "0" ]; then
      return 1;
    fi
  else
    check_mtddev $dev c $3
    if [ "$?" != "0" ]; then
      return 1;
    fi
  fi
  /bin/ln -s $dev /tmp/dev/$1
  if [ "$?" = "0" ]; then
    /bin/echo "$1 -> $dev"
  else
    /bin/echo "Can't create symbolic link from $dev to /tmp/dev/$1"
  fi
  return 0;
}

/bin/echo "Make symbolic links to MTD partitions"
link_mtddev local block
link_mtddev sysconfig block
link_mtddev hwconfig char

# Link to FIS directory partition is created only on old systems
# with monolitic RAM disk
#if [ ! -e /dev/local ]; then
#  link_mtddev FIS char create
#fi

/bin/echo


if [ "$RTYPE" = "CRAMFS" ]; then

#######################################
# Mount secondary flash image ---
# without RAM disk
#######################################

 if [ -e /dev/local ]; then
   /bin/echo "Mount /usr/local file system..."
   /bin/mount -n -t cramfs -o ro /dev/local /usr/local
   if [ "$?" = "0" ]; then
     /bin/echo "...done."
#     /bin/echo "Copy necessary files from /usr/local/sbin to /tmp..."
#     FLIST='havasrv ifplugd ifplugd.script'
#     for FILE in $FLIST; do
#       FILE2COPY=/usr/local/sbin/$FILE
#       /bin/echo $FILE2COPY
#       /bin/cp -p $FILE2COPY /tmp
#     done
   else
     /bin/echo "Can't mount secondary file system from flash."
   fi
 fi

elif [ "$RTYPE" = "RAMDISK" ]; then

#######################################
# Mount secondary flash image ---
# with RAM disk
#######################################

 if [ -e /dev/local ]; then
   /bin/echo "Try to copy secondary file system to RAM disk..."
   FS2RDSIZE=4096
   FS2RDDEV=/dev/ram1
   # mount secondary file system at temporary location...
   /bin/mount -n -t cramfs -o ro /dev/local /mnt
   if [ "$?" = "0" ]; then
     # ...create RAM disk for it...
     /bin/dd if=/dev/zero of=$FS2RDDEV bs=1k count=$FS2RDSIZE && \
     /bin/mke2fs -L "local" -vm0 $FS2RDDEV $FS2RDSIZE && \
     /bin/mount -n $FS2RDDEV /usr/local
     if [ "$?" = "0" ]; then
       # ...copy files to RAM disk...
       cur_dir=`pwd`
       cd /mnt
       #pushd /mnt
       /bin/cp -dpR * /usr/local
       #popd
       cd $cur_dir
       /bin/echo "...done."
     else
       /bin/echo "Can't create RAM disk for secondary file system"
     fi
     # ...and dismount flash image
     /bin/umount -n /mnt
   else
     /bin/echo "Can't mount secondary file system from flash"
   fi
   /bin/echo
 fi

fi # [ "$RTYPE" =  ]


#######################################
# Mount /config
#######################################
if [ "$RTYPE" != "JFFS2" ]; then
    mount -n -t jffs2 /dev/sysconfig /config
    if [ "$?" != "0" ];then
	echo "WARNING!! /config directory not mounted!"
        #/usr/sbin/led_blink.sh 0
        #/sbin/reboot
        SYSTEM_INVALID="yes"
        logger -t rc -- "/config directory not mounted!"
    fi
fi

#######################################
# Override some rc functions
#######################################

#Error overriding handler
f_()
{
echo ***Erroneous overriding call!!!
return 127
}

if [ -r /usr/local/etc/rc.in ]; then
 . /usr/local/etc/rc.in
fi


#######################################
# define & export necessary variables
#######################################

START="normal"
STARTTYPE="full"

export START
export STARTTYPE


if [ -f /etc/FS_NUMBER ]; then
    RFSNUM=`/bin/cat /etc/FS_NUMBER`
else
    RFSNUM=0
fi

KERNELR=`/bin/uname -r| /usr/bin/cut -d '.' -f 3 | /usr/bin/cut -d '-' -f 1`
KRNUM=`/bin/uname -v | /usr/bin/cut -d ' ' -f 1 | /usr/bin/cut -d '#' -f 2`

FSNUM=$(( $KRNUM*1000000 + $RFSNUM*1000))

if [ -e /dev/local ]; then
    FSNUM=$(( $FSNUM + 1000000000 ))
    PTTYPE=1
else
    PTTYPE=0
fi

export PTTYPE
export RFSNUM
export KRNUM
export KERNELR

echo KRNUM='"'$KRNUM'"' >> /var/run/hava.env
echo RFSNUM='"'$RFSNUM'"' >> /var/run/hava.env
echo PTTYPE='"'$PTTYPE'"' >> /var/run/hava.env
echo KERNELR='"'$KERNELR'"' >> /var/run/hava.env
echo export KRNUM RFSNUM KERNELR PTTYPE  >> /var/run/hava.env

if [ -z "$SYSTEM_INVALID" -a -n "$LFN_CONFIG_ENV" ]; then
 f_$LFN_CONFIG_ENV
else
 /bin/echo "Software version: $KRNUM.$RFSNUM.0, type $PTTYPE"
fi

: ${CONFIG_DEFAULT:="/config.default"}
: ${USR_LOCAL_SBIN:="/usr/sbin"}
export CONFIG_DEFAULT USR_LOCAL_SBIN

#######################################
# Proceed config directories and files
#######################################
if [ -z "$SYSTEM_INVALID" -a -n "$LFN_CONFIG_DIR" ]; then
 f_$LFN_CONFIG_DIR
fi


#######################################
# start reset catcher
#######################################
if [ -x /usr/local/sbin/reset_catcher.sh ]; then
  /usr/local/sbin/reset_catcher.sh &
else
  /usr/sbin/reset_catcher.sh &
fi

echo "1">/dev/led0

#*****************************************
if [ "$STARTTYPE" = "full" ]; then

#######################################
# Set host name
#######################################
if [ "$NODE" = "" ]; then
  NODE=`/usr/sbin/hwconfigmng --wifi_essid`
  : ${NODE:="HAVA"}
 /bin/hostname $NODE
fi
export NODE


#######################################
# Start syslogd
#######################################
if [ "$SYSLOGD" = "NO" -o "$SYSLOGD" = "No" -o "$SYSLOGD" = "no" -o "$SYSLOGD" = "nO" ];then
echo "*** Syslog disabled!"
else
: ${SYSLOGMARK:=0}
: ${SYSLOGBUFFSIZE:=500}
/sbin/syslogd -m $SYSLOGMARK -S -L -C $SYSLOGBUFFSIZE ${SYSLOGIP:+ -R $SYSLOGIP}
if [ "$SYSLOGIP" = "" ];then
 echo "*** network syslog sender disable"
else
 echo "*** syslogd started to the $SYSLOGIP host"
 #usleep 100000
fi
export SYSLOGBUFFSIZE SYSLOGIP SYSLOGMARK
fi

fi   ### if [ "$STARTTYPE" = "full" ] ###
#******************************************

#######################################
# Make additional initialization
#######################################
if [ "$LFN_INIT_EX" ]; then
 f_$LFN_INIT_EX
fi


#******************************************
if [ "$STARTTYPE" = "full" ]; then


##########################################
# Load additional drivers before network
##########################################
if [ "$LFN_PRE_NET_DRV" ]; then
 f_$LFN_PRE_NET_DRV
fi

#######################################
# Load network drivers
#######################################
  # Load MadWiFi driver
  /etc/ath_load.sh

   echo -n "load ethernet driver..."
   modprobe ixp425_eth
   if [ "$?" = "0" ];then
    echo "ok"
  else
    echo "FAIL!"
    SYSTEM_INVALID="yes"
    logger -t rc -- "failed to load ethernet driver"
  fi

  /bin/echo


#######################################
# Check and start aditional devices
#######################################
if [ "$LFN_POST_NET_DRV" ]; then
 f_$LFN_POST_NET_DRV
fi


#######################################
# Start network
#######################################
echo "0">/dev/led0; echo "1">/dev/led2

if [ "$LFN_PRE_NETUP" ]; then
 f_$LFN_PRE_NETUP
fi

if [ "$LFN_NETUP" ]; then
 f_$LFN_NETUP
 rc=$?
else
 rc=127
fi
if [ $rc -eq 127 ]; then
 /etc/rc.netup
fi

if [ "$LFN_POST_NETUP" ]; then
 f_$LFN_POST_NETUP
fi

echo "0">/dev/led0; echo "0">/dev/led2; echo "1">/dev/led1


fi   ### if [ "$STARTTYPE" = "full" ] ###
#*****************************************

#######################################
# Make additional startup
#######################################
if [ "$LFN_STARTUP_EX" ]; then
 f_$LFN_STARTUP_EX
fi

#******************************************
if [ "$STARTTYPE" = "full" ]; then

########################################################################
# start telnet. ONLY for debug purposes! remove it in production version
########################################################################
if [ "$INETDSTARTED" != "yes" ]; then
 /bin/inetd &
 INETDSTARTED="yes"
fi
export INETDSTARTED


#######################################
# print out system version
#######################################
if [ -x /usr/local/sbin/version ]; then
  VERSION=/usr/local/sbin/version
else
  VERSION=/sbin/version
fi

${VERSION}
${VERSION} | logger -t havaversion

#######################################
# Start hava if exists and exit
#######################################

if [  -z "$SYSTEM_INVALID" -a -n"$LFN_HAVA" ]; then
 f_$LFN_HAVA
 rc=$?
else
 rc=127
fi

if [ $rc -eq 127 ];  then
  ## probably /usr/local not mounted
  # stop watchdog
  /usr/sbin/wstop
  # run update daemon
  /usr/sbin/havarep -d
fi

else ### if [ "$STARTTYPE" = "full" ] ###
  # stop watchdog
  /usr/sbin/wstop
fi   ### if [ "$STARTTYPE" = "full" ] ###
#*****************************************

if [ "$LFN_POST_RC" ]; then
 f_$LFN_POST_RC
fi

exit 0
