import React, { Component } from "react";
import { getPrivateKey } from "../../constants/config";
import queryString from "query-string";
import strings from "../../constants/lang";
import "../../scss/SunFinance.css";
import { connect } from "react-redux";
import { JSEncrypt } from "jsencrypt";

// import ST_IVR_OTP from "../../components/SunTrip/IVR_OTP";
import SF_CHANGE_IVR_OTP from "../../components/SunFinance/CHANGE_IVR_OTP";

import { setFieldValue } from "../../actions/TextServices"
import { resetOTP, getRequestIDRemainTime, startCounter } from "../../actions/OTPServices"
import { showAlert, hideAlert, } from "../../actions/AlertServices"
import { PostVerify } from "../../actions/PostVerifyServices";


class CHANGE_IVR_OTPContainers extends Component {
  constructor(props) {
    super(props);
    this.state = { sctoken : "" };
  }

  componentDidMount() {
    const params = queryString.parse(this.props.location.search);

    const decrypt = new JSEncrypt();
    decrypt.setPrivateKey(getPrivateKey("SCSERVICE"));
    var uncrypted = decrypt.decrypt(params.sctoken);
    if (uncrypted) {
      this.setState({ sctoken: JSON.parse(uncrypted) });

      console.log(JSON.parse(uncrypted) )
      console.log("=======================")
    }
    else {
    }

    let requestIDRemainTimeParams = {
      RequestID: JSON.parse(uncrypted).requestId,
      sys_source: JSON.parse(uncrypted).sys_source
    };
    this.props.getRequestIDRemainTime(requestIDRemainTimeParams);
    document.fonts.load("50pt myFont");
  }

  componentDidUpdate(prevProps, prevState) {
    if (
      prevProps.GetRequestIDRemainTime.response !==
        this.props.GetRequestIDRemainTime.response &&
      this.props.GetRequestIDRemainTime.response !== null
    ) {
      clearInterval(this.props.counterID);
      this.props.startCounter();
    }

    if (this.props.counter <= 0) {
      clearInterval(this.props.counterID);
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
    let { requestId, sys_source } = queryString.parse(
      this.props.location.search
    );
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
    } else {
      return strings.OTP_Expired;
    }
  };

  isDisableSubmit = () => {
    return (
      !(this.props.ivrPassword1 &&
      this.props.ivrPassword2 &&
      this.props.ivrPassword3 &&
      this.props.ivrPassword4 &&
      this.props.NewPW &&
      this.props.ConfirmNewPW &&
      this.props.wOneTimePassword)
    );
  };

  handleSubmit = event => {
    event.preventDefault();
        if (this.props.NewPW === this.props.wConfirmNewPW) {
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

        const{
        requestId,
        sys_source
        } = this.state.sctoken

        const params  = {
        NewPW,
        ConfirmNewPW,
        wOneTimePassword,
        ivrPassword1,
        ivrPassword2,
        ivrPassword3,
        ivrPassword4,
        sys_source,
        requestId
        };
        this.props.PostVerify(params);
    } else {
        console.log("新密碼與確認新密碼不符");
    }
  };

  generateResetButtonContent = () => {
    let resetButtonContent;
    if (this.props.counter <= 0) {
      resetButtonContent = "重發短訊動態密碼 ";
    } else {
      let minutes = Math.floor(this.props.counter / 60);
      let seconds = this.props.counter - minutes * 60;
      seconds = seconds < 10 ? "0" + seconds : seconds;
      resetButtonContent = `重發短訊動態密碼 (${minutes}:${seconds})`;
    }
    return resetButtonContent;
  };

  render() {
    // if(this.state.sctoken === ""){
    //   return (
    //     <div/>
    //   );
    // }

    let {
      requestId,
      verify_digits,
      sys_source,
    } = this.state.sctoken;

    const params = queryString.parse(this.props.location.search);
    let {
      lang_code,
    } = params;

    let contentComponent;

    if (sys_source === "SUN") {
      contentComponent = (
        <SF_CHANGE_IVR_OTP
          sys_source={sys_source}
          requestId={requestId}
          verifyDigits={verify_digits}
          langCode={lang_code}
          verifyResult={this.props.PostVerifyStore}
          fieldChange={this.handleFieldChange}

          resetOTP={this.resetOTP}
          expireTimeCounter={this.props.counter}
          convertExpiredTime={this.convertExpiredTime()}
          resetButtonContent={this.generateResetButtonContent()}

          isDisableSubmit={this.isDisableSubmit()}
          handleSubmit={this.handleSubmit}
          hideAlert={this.props.hideAlert}
          showAlert={this.props.showAlert}
          showAlertFlag={this.props.showAlertFlag}
          history={this.props.history}

        />
      );      
    } else {
      // contentComponent = (
      //   <ST_IVR_OTP
      //     requestId={requestId}
      //     langCode={lang_code}
      //     submitData={this.props.PostVerify}
      //     verifyResult={this.props.PostVerifyStore}
      //     successurl={successurl}
      //     failurl={failurl}
      //     sys_source={sys_source}
      //     resetOTPResult={this.props.SetResetOTP}
      //     expireTimeCounter={this.props.counter}
      //     refreshValidationCode={this.genValidationCode}
      //     validationCodeMsg={this.props.validationCodeMsg}
      //     fieldChange={this.handleFieldChange}
      //     resetOTP={this.resetOTP}
      //     handleSubmit={this.handleSubmitSunTripTG}
      //     hideAlert={this.props.hideAlert}
      //     showAlert={this.props.showAlert}
      //     showAlertFlag={this.props.showAlertFlag}
      //     history={this.props.history}
      //     resetButtonContent={this.generateResetButtonContent()}
      //   />
      // );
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
  const { showAlertFlag } = state.AlertStore;
  const { SetResetOTP, GetRequestIDRemainTime, counter, counterID } = state.OTPStore;
  const PostVerifyStore = state.PostVerifyStore;

  return {
    PostVerifyStore,

    GetRequestIDRemainTime,
    counter,
    counterID,
    
    SetResetOTP,
    
    showAlertFlag,

    NewPW,
    ConfirmNewPW,
    ivrPassword1,
    ivrPassword2,
    ivrPassword3,
    ivrPassword4,
    wOneTimePassword,
  };
}

function mapDispatchToProps(dispatch) {
  return {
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
    showAlert: () => {
      dispatch(showAlert());
    },
    hideAlert: () => {
      dispatch(hideAlert());
    }
  };
}

export default connect(
  mapStateToProps,
  mapDispatchToProps
)(CHANGE_IVR_OTPContainers);
