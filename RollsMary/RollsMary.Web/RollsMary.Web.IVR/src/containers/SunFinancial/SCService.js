import React, { Component } from "react";
import queryString from "query-string";
import SunTripOrTG from "../../components/SunTripOrTG";
import Sun from "../../components/Sun";
import "../../scss/customer-input.css";
import { connect } from "react-redux";
import {
  getRequestIDRemainTime,
  postVerifyData,
  resetOTP
} from "../../actions/SunFinancialService";

class IVR extends Component {
  constructor(props) {
    super(props);
    this.state = {
      showAlertConfirm: false,
      expireTimeCounter: null,
      startCounting: false
    };
  }

  componentDidMount() {
    const params = queryString.parse(this.props.location.search);
    let requestIDRemainTimeParams = {
      wRequestID: params.requestId,
      sys_source: params.sys_source
    };
    this.props.getRequestIDRemainTime(requestIDRemainTimeParams);
  }

  componentDidUpdate(prevProps, prevState) {
    if (this.props.remainTimeContainer.response != null) {
      if (
        prevState.expireTimeCounter !==
        this.props.remainTimeContainer.response.RemainTime
      ) {
        if (this.state.startCounting !== true) {
          this.setState({
            expireTimeCounter: this.props.remainTimeContainer.response
              .RemainTime
          });
        }
      }
    }

    if (prevState.expireTimeCounter !== this.state.expireTimeCounter) {
      if (this.state.startCounting !== true) {
        this.setState({ startCounting: true });
        clearInterval(this.state.intervalId);
        this.setCounter();
      }
    }

    if (this.state.expireTimeCounter <= 0) {
      clearInterval(this.state.intervalId);
    }
  }

  componentWillUnmount() {
    clearInterval(this.state.intervalId);
  }

  setCounter = () => {
    if (this.state.expireTimeCounter != null) {
      let intervalId = (this.interval = setInterval(() => {
        this.setState({
          expireTimeCounter: this.state.expireTimeCounter - 1
        });
      }, 1000));
      this.setState({ intervalId: intervalId });
    }
  };

  render() {
    const params = queryString.parse(this.props.location.search);
    let {
      requestId,
      verify_digits,
      sys_source,
      lang_code,
      failurl,
      successurl,
      scRemark
    } = params;
    let contentComponent;
    if (sys_source === "TG" || sys_source === "SUNTRIP") {
      contentComponent = (
        <SunTripOrTG
          requestId={requestId}
          langCode={lang_code}          
          submitData={this.props.postVerifyData}
          verifyResult={this.props.verifyResult}
          successurl={successurl}
          failurl={failurl}
          sys_source={sys_source}
          resetOTP={this.props.resetOTP}
          resetOTPResult={this.props.resetOTPResult}
          expireTimeCounter={this.state.expireTimeCounter}
        />
      );
    } else {
      contentComponent = (
        <Sun
          requestId={requestId}
          verifyDigits={verify_digits}
          langCode={lang_code}
          scRemark={scRemark}
          submitData={this.props.postVerifyData}
          verifyResult={this.props.verifyResult}
          successurl={successurl}
          failurl={failurl}
          sys_source={sys_source}
          expireTimeCounter={this.state.expireTimeCounter}
        />
      );
    }
    return (
      <div className="firstDiv">
        <div className="mainDiv" id="mainDiv">
          <input type="hidden" id="valnumber" name="valnumber" />
          {contentComponent}
        </div>
      </div>
    );
  }
}

function mapStateToProps(state) {
  const {
    remainTime,
    verifyResult,
    resetOTPResult
  } = state.SunFinancial;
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
