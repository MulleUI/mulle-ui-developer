# mulle-ui-developer

#### 🎒 MulleUI developer kit for mulle-sde


**mulle-ui-developer** is a collection of *mulle-sde extensions* to support
development with [MulleUI](//github.com/MulleUI).


## Usage

The following examples show how to set up a *MulleUI* project with the
*mulle-sde* environment.

### Create a MulleUI game project (60Hz synced draw loop)

```
mkdir MyGame
cd MyGame
mulle-sde init -m mulle-ui/game-developer executable
```

This sets up an executable project with:
- `src/main.m` with a `UIApplicationRunDrawCallbackHz` draw callback at monitor-sync rate
- no test project by default; run `mulle-sde test init` to create one
- **MulleUIOS** + **MulleObjC-startup** as dependencies

Change `UIWindowFrameRateSynced` to a positive number (e.g. `60.0`) for a
fixed framerate, or `UIWindowFrameRateAsync` for an event-driven loop.


### Create a MulleUI app project (Foundation + Widgets, async event loop)

```
mkdir MyApp
cd MyApp
mulle-sde init -m mulle-ui/app-developer executable
```

This sets up an executable project with:
- `src/main.m` with a `UIApplication` + `UIWindow` async event-driven setup
- no test project by default; run `mulle-sde test init` to create one
- **MulleUIApp** + **MulleFoundation-startup** as dependencies


### Create a MulleUI demo project (minimal, no views/layers)

```
mkdir MyDemo
cd MyDemo
mulle-sde init -m mulle-ui/demo-developer executable
```

This sets up a minimal executable project with:
- `src/main.m` with a `UIApplicationRunDrawCallbackHz` draw callback at monitor-sync rate
- no test project by default; run `mulle-sde test init` to create one
- **MulleUIOS** + **MulleObjC-startup** as dependencies

> To use a different rendering backend:
> `mulle-sde config switch sdl`
> (or `sdl-d3d11` as an alternative to the default `glfw`)


### Don't create a project but get MulleUI libraries built

```
mulle-sde init -m mulle-ui/demo-developer none
mulle-sde craft
```

## Install

The install will need about 2 GB of free space.

The initial install will only add *mulle-sde* and *mulle-clang* to your
system. MulleUI itself will be fetched by *mulle-sde*, when you create
a new project (see **Usage** below).

These installation methods are available:

* **Packages**
* **Docker**
* **Script**


### Packages

OS      | Package manager | Command
--------|-----------------|-----------------------------------
macos   | homebrew        | `brew install mulle-kybernetik/software/mulle-ui-developer`
debian  | apt             | `sudo apt-get -y install mulle-ui-developer` (but see below)
ubuntu  | apt             | `sudo apt-get -y install mulle-ui-developer` (but see below)


#### apt

As prerequisites there are some very basic packages that need to be installed
first. They are usually present on anything but a barebones system.


##### Prerequisites

Package               | Comment
----------------------|--------------------------
`wget` or `curl`      | to fetch stuff
`gnupg`               | *apt-key* may require it
`lsb-release`         | For the repository source list
`apt-transport-https` | To let *apt-get* fetch via https
`sudo`                | Or run everything as root


```
apt-get install apt-transport-https gnupg lsb-release sudo wget
```

From here on it's assumed, that sudo is installed. If you don't have *sudo*,
edit out the *sudo* from the command lines and run everything as `root`


##### One line install

You can use this one-liner to do all the following steps in one:

```
wget -qO - https://raw.githubusercontent.com/MulleUI/mulle-ui-developer/release/bin/apt-installer | sudo sh
```


##### Install the GPG keys:

Otherwise first add the necessary key to *apt*:

```
wget -qO - "https://www.codeon.de/dists/codeon-pub.asc" | sudo apt-key add -
wget -qO - "https://www.mulle-kybernetik.com/dists/debian-admin-pub.asc" | sudo apt-key add -
```

##### Add the *apt* repository source list:

```
echo "deb [arch=amd64] http://download.codeon.de `lsb_release -c -s` main" | sudo tee /etc/apt/sources.list.d/codeon.de-main.list > /dev/null
echo "deb [arch=all] http://www.mulle-kybernetik.com `lsb_release -c -s` main" | sudo tee "/etc/apt/sources.list.d/mulle-kybernetik.com-main.list" > /dev/null
```

Now you are ready to install *mulle-ui-developer*:

```
sudo apt-get update
sudo apt-get install mulle-ui-developer
```


### Docker

There is a [Dockerfile](https://raw.githubusercontent.com/MulleUI/mulle-ui-developer/release/Dockerfile) in the project. To build and run an ephemeral development container named `mulle-ui-developer` based on ubuntu, do:

```
sudo docker build -t mulle-ui-developer 'https://raw.githubusercontent.com/MulleUI/mulle-ui-developer/release/Dockerfile'
sudo docker run --cap-add=SYS_PTRACE --security-opt seccomp=unconfined -i -t --rm mulle-ui-developer
```

### Script

*mulle-sde* provides an
[installer-all](https://raw.githubusercontent.com/mulle-sde/mulle-sde/release/bin/installer-all)
script to install *mulle-ui-developer* into `/usr` (or some other place).
This is suitable for environments without supported package managers like for
instance *Fedora* or *FreeBSD*.

Prerequisites         | Comment
----------------------|--------------------------
`build-essential`     | The usual compiler tools like cc, ar, nm
`curl`                | To fetch stuff, or substitute with wget
`cmake`               | Shoot for cmake 3.1 or higher
`sudo`                | Or run everything as root
`uuid-runtime`        | `uuidgen` is needed by mulle-sde
`bsdmainutils`        | Needed for `column`. A dependency that should go away...
`less`                | Should be optional, but isn't right now


#### Install into /usr with sudo

``` sh
curl -L -O 'https://raw.githubusercontent.com/mulle-sde/mulle-sde/release/bin/installer-all' && \
chmod 755 installer-all && \
sudo OTHER_PROJECTS="MulleUI/mulle-ui-developer;latest \
MulleFoundation/foundation-developer;latest \
MulleFoundation/mulle-foundation-developer;latest \
mulle-objc/mulle-objc-developer;latest \
mulle-c/mulle-c-developer;latest" \
SDE_PROJECTS="mulle-sde-developer;latest \
mulle-test;latest" \
./installer-all /usr
```

#### Install into ${HOME} (without sudo)

``` sh
curl -L -O 'https://raw.githubusercontent.com/mulle-sde/mulle-sde/release/bin/installer-all' && \
chmod 755 installer-all && \
OTHER_PROJECTS="MulleUI/mulle-ui-developer;latest \
MulleFoundation/foundation-developer;latest \
MulleFoundation/mulle-foundation-developer;latest \
mulle-objc/mulle-objc-developer;latest \
mulle-c/mulle-c-developer;latest" \
SDE_PROJECTS="mulle-sde-developer;latest \
mulle-test;latest" \
./installer-all ~ no
```

You will need to install [mulle-clang](//github.com/Codeon-GmbH/mulle-clang)
yourself though.


## Relations

![package relationships](dox/relationships.png)
