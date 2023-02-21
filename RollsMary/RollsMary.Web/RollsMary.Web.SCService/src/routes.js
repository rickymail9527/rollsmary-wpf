import Loadable from "react-loadable";
import Loading from "./components/Loading";

const routes = [
  {
    path: "/AUTH",
    name: "AUTH",
    component: Loadable({
      loader: () => import("./containers/Authorization/AuthRoutesContainers"),
      loading: Loading
    })
  },
  {
    path: "/AUTHV2",
    name: "AUTHV2",
    component: Loadable({
      loader: () => import("./containers/Authorization/AuthRoutesContainersV2"),
      loading: Loading
    })
  },

  {
    path: "/AUTH_FIVR_OTP",
    name: "AUTH_FIVR_OTP",
    component: Loadable({
      loader: () => import("./containers/Authorization/FIVR_OTPContainers"),
      loading: Loading
    })
  },

  {
    path: "/AUTH_IVR_OTP",
    name: "AUTH_IVR_OTP",
    component: Loadable({
      loader: () => import("./containers/Authorization/IVR_OTPContainers"),
      loading: Loading
    })
  },

  {
    path: "/AUTH_IVR_CAPTCHA",
    name: "AUTH_IVR_CAPTCHA",
    component: Loadable({
      loader: () => import("./containers/Authorization/IVR_CaptchaContainers"),
      loading: Loading
    })
  },

  {
    path: "/AUTH_RESET_FIVR_OTP",
    name: "AUTH_RESET_FIVR_OTP",
    component: Loadable({
      loader: () =>
        import("./containers/Authorization/Reset_FIVR_OTPContainers"),
      loading: Loading
    })
  },

  {
    path: "/AUTH_CHANGE_IVR_OTP",
    name: "AUTH_CHANGE_IVR_OTP",
    component: Loadable({
      loader: () =>
        import("./containers/Authorization/Change_IVR_OTPContainers"),
      loading: Loading
    })
  },

  {
    path: "/AUTH_CHANGE_FIVR_OTP",
    name: "AUTH_CHANGE_FIVR_OTP",
    component: Loadable({
      loader: () =>
        import("./containers/Authorization/Change_FIVR_OTPContainers"),
      loading: Loading
    })
  },


  {
    path: "/AUTH_CAPTCHA",
    name: "AUTH_CAPTCHA",
    component: Loadable({
      loader: () => import("./containers/Authorization/CaptchaContainers"),
      loading: Loading
    })
  }
];

export default routes;
