
import Loadable from "react-loadable";
import Loading from "./components/Loading";

const BTM = Loadable({
  loader: () => import("./containers/BTM/SubmitExpenseContainers"),
  loading: Loading
});

const SunFinance = Loadable({
  loader: () => import("./containers/SunFinance/SunFinanceContainer"),
  loading: Loading
});




const routes = [
  { path: "/BTM", name: "BTM", component: BTM },
  { path: "/SunFinance", name: "SunFinance", component: SunFinance },


  { path: "/Auth_IVR_OTP", name: "Auth_IVR_OTP", component: Loadable({
    loader: () => import("./containers/Authorization/IVR_OTPContainers"),
    loading: Loading
  })},

  { path: "/Auth_IVR_CAPTCHA", name: "Auth_IVR_CAPTCHA", component: Loadable({
    loader: () => import("./containers/Authorization/IVR_CAPTCHAContainers"),
    loading: Loading
  })},

  { path: "/Auth_RESET_FIVR_OTP", name: "Auth_RESET_FIVR_OTP", component: Loadable({
    loader: () => import("./containers/Authorization/RESET_FIVR_OTPContainers"),
    loading: Loading
  })},

  { path: "/Auth_CHANGE_IVR_OTP", name: "Auth_CHANGE_IVR_OTP", component: Loadable({
    loader: () => import("./containers/Authorization/CHANGE_IVR_OTPContainers"),
    loading: Loading
  })},

  { path: "/Auth_CAPTCHA", name: "Auth_CAPTCHA", component: Loadable({
    loader: () => import("./containers/Authorization/CAPTCHAContainers"),
    loading: Loading
  })},
];

export default routes;
