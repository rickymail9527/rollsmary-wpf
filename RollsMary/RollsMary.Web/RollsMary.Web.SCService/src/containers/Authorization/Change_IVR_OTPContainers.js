import React, { Component } from "react";
import { getPrivateKey } from "../../constants/config";
import queryString from "query-string";
import strings from "../../constants/lang";
import "../../scss/SunFinance.css";
import { connect } from "react-redux";
import { JSEncrypt } from "jsencrypt";

import SfPageLock from "../../components/PageLock";
// import ST_IVR_OTP from "../../components/SunTrip/IVR_OTP";
import SfChangeIVROTP from "../../components/SunFinance/Change_IVR_OTP";

import { setFieldValue } from "../../actions/TextServices";
import {
  resetOTP,
  getRequestIDRemainTime,
  startCounter
} from "../../actions/OTPServices";
import { getAgentInfo } from "../../actions/AgentInfoServices";
import { pageLock, showAlert, hideAlert } from "../../actions/AlertServices";
import { PostVerify } from "../../actions/PostVerifyServices";
import { rtnFail } from "../../utils/apiUtils"
import { PostLog } from "../../actions/LogServices";
import convertSCToken from "../../utils/convertSCToken";

class Change_IVR_OTPContainers extends Component {
  constructor(props) {
    super(props);
    this.state = { sctoken: "" };
  }

  componentDidMount() {
    const params = queryString.parse(this.props.location.search);

    const decrypt = new JSEncrypt();
    decrypt.setPrivateKey(getPrivateKey("SCSERVICE"));
    var uncrypted_s = decrypt.decrypt(params.sctoken);    
    if (uncrypted_s) {
      var uncrypted = convertSCToken(uncrypted_s)
      this.setState({ sctoken: JSON.parse(uncrypted) });

      // console.log(JSON.parse(uncrypted));
      // console.log("=======================");

      let params = {
        RequestID: JSON.parse(uncrypted).requestId,
        ProcessID: 'CALL_SCSERVICE',
        QueryStr: JSON.stringify(JSON.parse(uncrypted)) + ' ' + this.props.location.search
      };

      this.props.PostLog(params);

      if (JSON.parse(uncrypted).sys_function !== "IVR_CHANGE") {
        this.props.pageLock();
      }

      let requestIDRemainTimeParams = {
        RequestID: JSON.parse(uncrypted).requestId,
        sys_source: JSON.parse(uncrypted).sys_source
      };
      this.props.getRequestIDRemainTime(requestIDRemainTimeParams);
      this.props.getAgentInfo({
        agentCodeIn: JSON.parse(uncrypted).agentcodein
      });
    } else {
      this.props.pageLock();
    }
  }

  componentDidUpdate(prevProps, prevState) {
    const { successURL, failURL } = queryString.parse(
      this.props.location.search
    );

    if (this.props.pagelock === true) {
      this.props.showAlert("", strings.errorOccur);
      window.location = failURL;
    }

    if (
      prevProps.GetRequestIDRemainTime.response !==
        this.props.GetRequestIDRemainTime.response &&
      this.props.GetRequestIDRemainTime.response !== null
    ) {
      clearInterval(this.props.counterID);
      this.props.startCounter();
    }

    if (
      prevProps.SetResetOTP.response !== this.props.SetResetOTP.response &&
      this.props.SetResetOTP.response !== null
    ) {
      let requestIDRemainTimeParams = {
        RequestID: this.state.sctoken.requestId,
        sys_source: this.state.sctoken.sys_source
      };
      this.props.getRequestIDRemainTime(requestIDRemainTimeParams);
    }

    if (this.props.counter <= 0) {
      clearInterval(this.props.counterID);
    }



    if (
      this.props.PostVerifyStore.processState === 2 &&
      this.props.PostVerifyStore.response.wSuccess //&&
      // this.props.showAlertFlag === false &&
      // prevProps.showAlertFlag === true
    ) {
      window.location = successURL;
    }

    if (
      this.props.PostVerifyStore.processState === 3 &&
      this.props.showAlertFlag === false &&
      prevProps.showAlertFlag === true
    ) {
      if (rtnFail(this.props.PostVerifyStore.error.wMsgNo))
      {
        // console.log("FailURL")
        // console.log(this.props)
        window.location = failURL;
      } 
    }
  }

  componentWillUnmount() {
    clearInterval(this.props.counterID);
  }

  handleFieldChange = event => {
    this.props.setFieldValue(event.target.name, event.target.value);
  };

  resetOTP = event => {
    event.preventDefault();
    const { requestId, sys_source } = this.state.sctoken;

    const resetParams = {
      requestId: requestId,
      sys_source: sys_source
    };

    this.props.resetOTP(resetParams);
  };

  convertExpiredTime = () => {
    const { langCode } = queryString.parse(this.props.location.search);
    if (this.props.counter === null) {
      return "";
    } else if (this.props.counter > 0) {
      switch (langCode) {
        case "zh-TW":
          return `(短訊動態密碼在 ${this.props.counter} 秒後失效)`;
        case "zh-CN":
          return `(短讯动态密码在 ${this.props.counter} 秒后失效`;
        case "en-US":
          return `(The SMS dynamic password will expire in  ${
            this.props.counter
          } seconds)`;
        case "ja-JP":
          return `(SMSワンタイムパスワードは ${
            this.props.counter
          } 秒後に失効します)`;
        case "ko-KR":
          return `(SMS 동태 암호는 ${
            this.props.counter
          } 초 후에 효력이 상실됩니다)`;
        case "th-TH":
          return `(รหัสผ่านใหม่ SMS จะหมดเวลาหลัง ${
            this.props.counter
          } วินาที)`;
        default:
          return `(短訊動態密碼在 ${this.props.counter} 秒後失效)`;
      }
    } else if (this.props.counter < 0){
      return "";
    } else {
      return strings.OTP_Expired;
    }
  };

  isDisableSubmit = () => {
    return !(
      this.props.ivrPassword1 &&
      this.props.ivrPassword2 &&
      this.props.ivrPassword3 &&
      this.props.ivrPassword4 &&
      this.props.NewPW &&
      this.props.ConfirmNewPW &&
      this.props.wOneTimePassword
    );
  };

  handleSubmit = event => {
    event.preventDefault();
    console.log(this.props.NewPW.length);
    if (this.props.NewPW.length < 6 || this.props.NewPW.length > 10) {
      this.props.showAlert("", strings.reEnterPw);
    } else if (this.props.NewPW !== this.props.ConfirmNewPW) {
      this.props.showAlert("", strings.pwMismatch);
    } else {
      event.preventDefault();

      const {
        NewPW,
        ConfirmNewPW,
        ivrPassword1,
        ivrPassword2,
        ivrPassword3,
        ivrPassword4,
        wOneTimePassword
      } = this.props;

      const { requestId, sys_source, sys_function } = this.state.sctoken;

      const { notifyURL } = queryString.parse(this.props.location.search);

      const params = {
        NewPW,
        ConfirmNewPW,
        wOneTimePassword,
        ivrPassword1,
        ivrPassword2,
        ivrPassword3,
        ivrPassword4,
        sys_source,
        sys_function,
        requestId,
        notifyURL
      };
      this.props.PostVerify(params);
    }
  };

  generateResetButtonContent = () => {
    let resetButtonContent;
    if (this.props.counter < 0) {
      resetButtonContent = strings.send_OTP;
    } else if (this.props.counter === 0) {
      resetButtonContent = strings.errorOccur;
    } else {
      let minutes = Math.floor(this.props.counter / 60);
      let seconds = this.props.counter - minutes * 60;
      seconds = seconds < 10 ? "0" + seconds : seconds;
      resetButtonContent = strings.resend_OTP;
    }
    return resetButtonContent;
  };

  render() {
    let {
      requestId,
      verify_digits,
      sys_source,
      sys_function
    } = this.state.sctoken;

    let agentcname;
    let agentcode;
    if (this.props.AgentInfoStore.processState === 2) {
      const { AgentCName, AgentCode } = this.props.AgentInfoStore.response;
      agentcname = AgentCName;
      agentcode = AgentCode;
    }

    const params = queryString.parse(this.props.location.search);
    let { lang_code } = params;

    let contentComponent;

    if (sys_source === "SUN") {
      contentComponent = (
        <SfChangeIVROTP
          sys_source={sys_source}
          sys_function={sys_function}
          agentCName={agentcname}
          requestId={requestId}
          verifyDigits={verify_digits}
          langCode={lang_code}
          agentCode={agentcode}
          verifyResult={this.props.PostVerifyStore}
          fieldChange={this.handleFieldChange}
          resetOTP={this.resetOTP}
          expireTimeCounter={this.props.counter}
          convertExpiredTime={this.convertExpiredTime()}
          resetButtonContent={this.generateResetButtonContent()}
          isDisableSubmit={this.isDisableSubmit()}
          handleSubmit={this.handleSubmit}
          msgheader={this.props.msgheader}
          msg={this.props.msg}
          showAlert={this.props.showAlert}
          hideAlert={this.props.hideAlert}
          showAlertFlag={this.props.showAlertFlag}
          history={this.props.history}
        />
      );
    } else {
      contentComponent = (
        <SfPageLock
          langCode={lang_code}
          msgheader={this.props.msgheader}
          msg={this.props.msg}
          showAlert={this.props.showAlert}
          hideAlert={this.props.hideAlert}
          showAlertFlag={this.props.showAlertFlag}
          history={this.props.history}
        />
      );
    }

    return (
      <div className="firstDiv">
        <div className="mainDiv" id="mainDiv">
          <canvas id="textCanvas" ref="textCanvas1" />
          <input type="hidden" id="valnumber" name="valnumber" />
          {contentComponent}
        </div>
      </div>
    );
  }
}

function mapStateToProps(state) {
  const {
    NewPW,
    ConfirmNewPW,
    ivrPassword1,
    ivrPassword2,
    ivrPassword3,
    ivrPassword4,
    wOneTimePassword
  } = state.TextStore;
  const { pagelock, msgheader, msg, showAlertFlag } = state.AlertStore;
  const {
    SetResetOTP,
    GetRequestIDRemainTime,
    counter,
    counterID
  } = state.OTPStore;
  const PostVerifyStore = state.PostVerifyStore;
  const AgentInfoStore = state.AgentInfoStore;

  console.log(AgentInfoStore);

  return {
    PostVerifyStore,

    GetRequestIDRemainTime,
    counter,
    counterID,

    SetResetOTP,

    pagelock,
    msgheader,
    msg,
    showAlertFlag,

    NewPW,
    ConfirmNewPW,
    ivrPassword1,
    ivrPassword2,
    ivrPassword3,
    ivrPassword4,
    wOneTimePassword,
    AgentInfoStore
  };
}

function mapDispatchToProps(dispatch) {
  return {
    PostLog: params => {
      dispatch(PostLog(params));
    },
    getRequestIDRemainTime: params => {
      dispatch(getRequestIDRemainTime(params));
    },
    resetOTP: params => {
      dispatch(resetOTP(params));
    },
    startCounter: () => {
      dispatch(startCounter());
    },
    PostVerify: params => {
      dispatch(PostVerify(params));
    },
    setFieldValue: (fieldName, value) => {
      dispatch(setFieldValue(fieldName, value));
    },
    pageLock: () => {
      dispatch(pageLock());
    },
    showAlert: (msgheader, msg) => {
      dispatch(showAlert(msgheader, msg));
    },
    hideAlert: () => {
      dispatch(hideAlert());
    },
    getAgentInfo: params => {
      dispatch(getAgentInfo(params));
    }
  };
}

export default connect(
  mapStateToProps,
  mapDispatchToProps
)(Change_IVR_OTPContainers);
