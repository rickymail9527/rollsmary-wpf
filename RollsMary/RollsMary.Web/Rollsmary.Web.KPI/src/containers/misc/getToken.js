import React, { Component } from "react";
import PropTypes from "prop-types";
import { connect } from "react-redux";
import { Redirect } from "react-router-dom";
import Counterpart from "counterpart";
import { GetTokenServices } from '../../actions/getTokenServices';
import { Utils } from '../../utils/utils';
import 'spinkit/css/spinkit.css';

class getToken extends Component {
  constructor( props ) {
    super( props );

    this.getTokenServices = new GetTokenServices();

    this.state = {
      activeTab: 'M',
      activeClass: 'active',
      redirectToReferrer: false,
      redirectFrom: '/kpi',
      redirectTo: '/',
    }
  }

  redirectTo( item ) {
    this.setState({
        redirectToReferrer: true,
        redirectTo: item,
    });
  }

  componentWillMount() {
    //let cypher = Qs.parse(this.props.location.search).cypher;    --- use query-string module
    let cypher = Utils.getParameterByName( 'cypher', this.props.location.search );
    cypher = cypher.replace(/ /g, '+');  //--- replace all space
    console.log('-----------------');
    console.log(cypher);
    console.log('----------------------')
    console.log(this.props.location.search);
    if(cypher){
        this.props.dispatch(
            this.getTokenServices.getToken (
                cypher
            )
        );
    }
  }

  render() {
    const { token, getTokenLoading, tokenError} = this.props;
    console.log('--- token error---   ' + tokenError);
    console.log('----token --   ' + token);

    if (token !== null && token !== '') {
        return (
            <Redirect from='/' to ='/kpi' />
        )

        
    }
    return (
        <div className="container">
            { tokenError && (token === null || token === '' ) &&
              <div>
                <h1>5001! </h1>
                <p>{tokenError.message} </p>
                <p> Try it again</p>
              </div>
            }
            { getTokenLoading === true &&
              <div className="kip-loading" style={{height:document.body.scrollHeight}}>
                <div className="sk-circle sk-circle">
                  <div className="sk-circle1 sk-child"></div>
                  <div className="sk-circle2 sk-child"></div>
                  <div className="sk-circle3 sk-child"></div>
                  <div className="sk-circle4 sk-child"></div>
                  <div className="sk-circle5 sk-child"></div>
                  <div className="sk-circle6 sk-child"></div>
                  <div className="sk-circle7 sk-child"></div>
                  <div className="sk-circle8 sk-child"></div>
                  <div className="sk-circle9 sk-child"></div>
                  <div className="sk-circle10 sk-child"></div>
                  <div className="sk-circle11 sk-child"></div>
                  <div className="sk-circle12 sk-child"></div>
                </div> 
              </div>
          }
        </div>
    );
  }
}

getToken.contextTypes = {
  store: PropTypes.object.isRequired,
  router: PropTypes.object.isRequired
};

function mapStateToProps(state) {
  const { kpiStore } = state;
  return {
      token: kpiStore.token,
      getTokenLoading: kpiStore.tokenLoading,
      tokenError: kpiStore.tokenError
  };
}

export default connect(
  mapStateToProps
)(getToken);