import React from 'react';
import Loadable from 'react-loadable'

import DefaultLayout from './containers/app/app';

function Loading() {
  return <div>Loading...</div>;
}

const Develop = Loadable({
  loader: () => import('./containers/develop/develop'),
  loading: Loading,
});

const ReturnM = Loadable({
  loader: () => import('./containers/returnM/returnM'),
  loading: Loading,
});

const Summary = Loadable({
  loader: () => import('./containers/kpi/kpi'),
  loading: Loading,
});

const PerformanceM = Loadable({
  loader: () => import('./containers/performanceM/performanceM'),
  loading: Loading,
});

const GetToken = Loadable({
  loader: () => import('./containers/misc/getToken'),
  loading: Loading,
});

// https://github.com/ReactTraining/react-router/tree/master/packages/react-router-config
const routes = [
  { path: '/', name: 'Home', component: DefaultLayout, exact: true },
  { path: '/develop', name: 'Develop', component: Develop },
  { path: '/returnM', name: 'ReturnM', component: ReturnM },
  { path: '/kpi', name: 'Summary', component: Summary },
  { path: '/getToken', name: 'Token', component: GetToken },
  { path: '/performanceM', name: 'PerformanceM', component: PerformanceM },
  { path: '/performanceC', name: 'PerformanceC', component: PerformanceM },
  { path: '/performanceL', name: 'PerformanceL', component: PerformanceM },
];

export default routes;
