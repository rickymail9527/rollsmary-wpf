import { createStore, applyMiddleware, combineReducers, compose } from "redux";
import thunkMiddleware from "redux-thunk";
import { createLogger } from "redux-logger";
import  SunFinancialStore from "../reducers/SunFinancialStore"
import  SubmitExpenseStore from "../reducers/SubmitExpenseStore"
import  PostVerifyStore from "../reducers/PostVerifyStore"

const logger = createLogger({collapsed:true});
const rootReducer = combineReducers({
  PostVerifyStore,
  SunFinancialStore,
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