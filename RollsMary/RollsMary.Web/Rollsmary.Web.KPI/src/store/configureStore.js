import { createStore, applyMiddleware, combineReducers, compose } from "redux";
import { routerReducer } from "react-router-redux";
import thunkMiddleware from "redux-thunk";
import { createLogger } from "redux-logger";

import kpiStore from "../reducers/kpiStore";

const logger = createLogger();
const rootReducer = combineReducers(
    {
        kpiStore,
        routing: routerReducer
    }
);

const initialState = {};

export default function configureStore() {
    let store;

    if (module.hot) {
        store = createStore(rootReducer, initialState, compose(
            applyMiddleware(thunkMiddleware, logger),
            window.devToolsExtension ? window.devToolsExtension() : f => f
        ));
    }
    else {
        store = createStore(rootReducer, initialState, compose(
            applyMiddleware(thunkMiddleware), f => f
        ));
    }

    return store;
}