import React, { Component } from "react";
import "../../scss/App.css";
import routes from "../../routes";
import { Switch, Route } from "react-router-dom";

class App extends Component {
  
  render() {    
    return (
      <div className="App">
        <Switch>
          {routes.map((route, idx) => {
            return route.component ? (
              <Route
                key={idx}
                path={route.path}
                exact={route.exact}
                name={route.name}
                render={props => <route.component {...props} />}
              />
            ) : null;
          })}
        </Switch>
      </div>
    );
  }
}

export default App;
