import './polyfill'
import React from 'react';
import ReactDOM from 'react-dom';
import { Provider } from "react-redux";
import { BrowserRouter, Switch, Route } from "react-router-dom";

import './index.css';
// Styles
// CoreUI Icons Set
import '@coreui/icons/css/coreui-icons.min.css';
// Import Flag Icons Set
import 'flag-icon-css/css/flag-icon.min.css';
// Import Font Awesome Icons Set
import 'font-awesome/css/font-awesome.min.css';
// Import Simple Line Icons Set
import 'simple-line-icons/css/simple-line-icons.css';
// Import Main styles for this application
import './scss/style.css'

import App from './containers/app/app';
// import ReturnM from './containers/appsReturnM/ReturnM';
// import Summary from './containers/appsSummary/Summary';
// import SummaryArea from './containers/appsSummaryArea/SummaryArea';
// import PerformanceM from './containers/appsPerformanceM/PerformanceM';
// import PerformanceArea from './containers/appsPerformanceArea/PerformanceArea';

import configureStore from "./store/configureStore";
import Lang from "./constants/lang.js";


import NotFound from "./containers/misc/NotFound";
import registerServiceWorker from './registerServiceWorker';

const store = configureStore();
ReactDOM.render(
    <Provider store={store}>
      <BrowserRouter>
        <Switch>
            <Route path="/" name="Home" component={App} />
            {/* <Route path="/appsReturnM" name="KpiReturnM" component={ReturnM} />
            <Route path="/appsSummary" name="KpiSummary" component={Summary} />
            <Route path="/appsSummaryArea" name="KpiSummaryArea" component={SummaryArea} />
            <Route path="/appsPerformanceM" name="KpiPerformanceM" component={PerformanceM} />
            <Route path="/appsPerformanceArea" name="KpiPerformanceArea" component={PerformanceArea} /> */}
            <Route path="*" component={NotFound} />
        </Switch>
      </BrowserRouter>
    </Provider>, document.getElementById('root'));
registerServiceWorker();
