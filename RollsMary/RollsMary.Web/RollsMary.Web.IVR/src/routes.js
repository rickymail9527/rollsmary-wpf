import React from "react";
import Loadable from "react-loadable";
import { ClipLoader } from "halogenium";
import ReactStrap  from "./components/ReactStrap";
function Loading() {
  return (
    <div
      style={{
        height: "100vh",
        display: "flex",
        alignItems: "center",
        justifyContent: "center"
      }}
    >
      <ClipLoader color="#637203" size="50vw" margin="4px" />
    </div>
  );
}

const SunTrip = Loadable({
  loader: () => import("./containers/SunTrip/IVR"),
  loading: Loading
});

const SCService = Loadable({
  loader: () => import("./containers/SunFinancial/SCService"),
  loading: Loading
});

// https://github.com/ReactTraining/react-router/tree/master/packages/react-router-config
const routes = [
  //{ path: "/", name: "Home", component: DefaultLayout, exact: true },
  { path: "/SunTrip", name: "SunTrip", component: SunTrip },
  { path: "/SunFinancial", name: "SunFinancial", component: SCService },
    // { path: "/ReactStrap", name: "ReactStrap", component: ReactStrap },
];

export default routes;
