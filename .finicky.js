// Finicky is the default browser and opens every link from other apps in the
// work Chrome profile. Links clicked inside Chrome stay in their own profile.
// https://github.com/johnste/finicky/wiki/Configuration-(v4)

// The profile's folder name, the end of "Profile Path" in chrome://version.
const workProfileFolder = "Default";

export default {
  // macOS 27 blocks Finicky from looking up profiles by name, so this passes
  // the folder to Chrome: https://github.com/johnste/finicky/issues/556
  defaultBrowser: (url) => ({
    name: "Google Chrome",
    args: ["-n", "--args", `--profile-directory=${workProfileFolder}`, url.href],
  }),
};
