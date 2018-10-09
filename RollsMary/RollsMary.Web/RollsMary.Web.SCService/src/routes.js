import React from "react";
import Loadable from "react-loadable";
import { ClipLoader } from "halogenium";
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

const BTM = Loadable({
  loader: () => import("./containers/BTM/SubmitExpenseContainers"),
  loading: Loading
});

// const SunFinancial = Loadable({
//   loader: () => import("./containers/SunFinancial/SunFinancial"),
//   loading: Loading
// });

// https://github.com/ReactTraining/react-router/tree/master/packages/react-router-config
const routes = [
  { path: "/BTM", name: "BTM", component: BTM },
  // { path: "/SunFinancial", name: "SunFinancial", component: SunFinancial },
];

export default routes;
