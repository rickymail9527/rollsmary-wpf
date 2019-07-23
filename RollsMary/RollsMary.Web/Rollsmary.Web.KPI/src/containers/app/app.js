import React, { Component } from 'react';
import PropTypes from "prop-types";
import { Redirect, Switch, Route } from "react-router-dom";
import { Container } from 'reactstrap';
import { connect } from "react-redux";
import Counterpart from "counterpart";

import { AppHeader } from '@coreui/react';

import DefaultHeader from "../../components/main/Header";
import routes from '../../routes';
class app extends Component {
  constructor(props) {
    super(props);
    Counterpart.setLocale("zh-TW");
  }

  render() {
    return (
      <div className="app">
        <AppHeader fixed>
          <DefaultHeader location = {this.props.location} />
        </AppHeader>
        <div className="app-body">
          <main className="main">
            {/*<Container fluid>*/}
              <Switch>
                {routes.map((route, idx) => {
                    return route.component ? (<Route key={idx} path={route.path} exact={route.exact} name={route.name} render={props => (
                        <route.component {...props} />
                      )} />)
                      : (null);
                  },
                )}
                <Redirect from="/" to="/kpi" />
              </Switch>
            {/*</Container>*/}
          </main>
        </div>
      </div>
    );
  }
}

app.contextTypes = {
  router: PropTypes.object.isRequired,
  store: PropTypes.object.isRequired
};

const mapStateToProps = (state) => {
  const { langCd } = state;
  return {
      langCd: langCd
  };
};

export default connect(
  mapStateToProps
)(app);
