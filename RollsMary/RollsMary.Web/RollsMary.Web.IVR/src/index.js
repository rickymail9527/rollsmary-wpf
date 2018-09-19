import React from 'react';
import ReactDOM from 'react-dom';
import App from './containers/app/App';
import registerServiceWorker from './registerServiceWorker';
import "./scss/main.css";
import "./index.css"
import { Provider } from "react-redux";
import { BrowserRouter, Switch, Route } from "react-router-dom";
import configureStore from "./store/configureStore";

export const store = configureStore();

ReactDOM.render(<Provider store={store}>
    <BrowserRouter>
        <App/>
    </BrowserRouter>
</Provider>, document.getElementById('root'));
registerServiceWorker();
