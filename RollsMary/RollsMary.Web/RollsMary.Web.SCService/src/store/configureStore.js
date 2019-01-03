import { createStore, applyMiddleware, combineReducers, compose } from "redux";
import thunkMiddleware from "redux-thunk";
import { createLogger } from "redux-logger";
import  SunFinanceStore from "../reducers/SunFinanceStore"
import  SubmitExpenseStore from "../reducers/SubmitExpenseStore"
import  PostVerifyStore from "../reducers/PostVerifyStore"
import  TextStore from "../reducers/TextStore"
import  OTPStore from "../reducers/OTPStore"
import  AlertStore from "../reducers/AlertStore"
import  CAPTCHAStore from "../reducers/CAPTCHAStore"

const logger = createLogger({collapsed:true});
const rootReducer = combineReducers({
  TextStore,
  AlertStore,
  OTPStore,
  CAPTCHAStore,
  PostVerifyStore,
  SunFinanceStore,
  SubmitExpenseStore
});

const initialState = {};

export default function configureStore() {
  let store;

  if (module.hot) {
    store = createStore(
      rootReducer,
      initialState,
      compose(
        applyMiddleware(thunkMiddleware, logger),
        window.devToolsExtension ? window.devToolsExtension() : f => f
      )
    );
  } else {
    store = createStore(
      rootReducer,
      initialState,
      compose(
        applyMiddleware(thunkMiddleware),
        f => f
      )
    );
  }

  return store;
}