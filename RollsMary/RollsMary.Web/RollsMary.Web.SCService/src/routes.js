
import Loadable from "react-loadable";
import Loading from "./components/Loading";

const BTM = Loadable({
  loader: () => import("./containers/BTM/SubmitExpenseContainers"),
  loading: Loading
});

const SunFinancial = Loadable({
  loader: () => import("./containers/SunFinancial/SunFinancialContainer"),
  loading: Loading
});

// https://github.com/ReactTraining/react-router/tree/master/packages/react-router-config
const routes = [
  { path: "/RollsMary.WebAPI.SCService/BTM", name: "BTM", component: BTM },
  { path: "/RollsMary.WebAPI.SCService/SunFinancial", name: "SunFinancial", component: SunFinancial },
];

export default routes;
