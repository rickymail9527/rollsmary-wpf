import React, { Component } from "react";
import queryString from "query-string";
import "../../scss/SunTrip.css";
import SunTrip from "../../components/SunTrip/SunTrip";
import PaymentProcess from "../../components/SunTrip/PaymentProcess";
import { connect } from "react-redux";
import { Redirect } from "react-router";
import {
  getRequestIDRemainTime,
  postVerifyData,
  resetOTP
} from "../../actions/SunFinancialService";

export class IVR extends Component {

  /*Update textbox value to state*/
  updateState = e => {
    let value = e.target.value;
    this.setState({ [e.target.name]: value });
  };

  checkRedirect = () => {
    if (this.props.verifyResult.response.wSuccess === "True") {
      return <Redirect to="/success" />;
    } else {
      return <Redirect to="/fail" />;
    }
  };

  render() {
    const params = queryString.parse(this.props.location.search);
    let {
      requestId,
      sys_source,
      failurl,
      successurl,
      expense
    } = params;

    return (
      <React.Fragment>
        {!this.props.verifyResult.isPosting ? (
          <SunTrip
            expense={expense}
            requestId={requestId}
            verifyResult={this.props.verifyResult}
            successurl={successurl}
            failurl={failurl}
            sys_source={sys_source}
            submitData={this.props.postVerifyData}
          />
        ) : (
          <PaymentProcess />
        )}
        {this.props.verifyResult.isSuccess && <this.checkRedirect />}
      </React.Fragment>
    );
  }
}

function mapStateToProps(state) {
  const { remainTime, verifyResult, resetOTPResult } = state.SunFinancial;
  return {
    remainTimeContainer: remainTime,
    verifyResult: verifyResult,
    resetOTPResult: resetOTPResult
  };
}

function mapDispatchToProps(dispatch) {
  return {
    // This function will be available in component as `this.props.fetchTodos`
    getRequestIDRemainTime: params => {
      dispatch(getRequestIDRemainTime(params));
    },
    postVerifyData: params => {
      dispatch(postVerifyData(params));
    },
    resetOTP: params => {
      dispatch(resetOTP(params));
    }
  };
}

// We are using `connect` function to wrap our component with special component, which will provide to container all needed data.
export default connect(
  mapStateToProps,
  mapDispatchToProps
)(IVR);
