import React, { Component } from "react";
import queryString from "query-string";
import SunTripOrTG from "../../components/SunFinancial/SunTripOrTG";
import Sun from "../../components/SunFinancial/Sun";
import SubmitExpense from "../../components/BTM/SubmitExpense";
import PaymentProcess from "../../components/BTM/PaymentProcess";
import Loading from "../../components/Loading";
import strings from "../../constants/lang";
import "../../scss/SunFinanical.css";
import { connect } from "react-redux";
import { PostVerify } from "../../actions/PostVerifyServices";
import {
  getRequestIDRemainTime,
  resetOTP,
  startCounter,
  setValidationCode,
  setFieldValue,
  showAlert,
  hideAlert,
  setValidationCodeMsg
} from "../../actions/SunFinancialService";

class SunFinancialIVR extends Component {
  componentDidMount() {
    const params = queryString.parse(this.props.location.search);
    let requestIDRemainTimeParams = {
      RequestID: params.requestId,
      sys_source: params.sys_source
    };
    this.props.getRequestIDRemainTime(requestIDRemainTimeParams);
    document.fonts.load("50pt myFont");
    this.genValidationCode();
  }

  componentDidUpdate(prevProps, prevState) {
    if (
      prevProps.GetRequestIDRemainTime.response !==
        this.props.GetRequestIDRemainTime.response &&
      this.props.GetRequestIDRemainTime.response !== null
    ) {
      clearInterval(this.props.counterID);
      //this.props.startCounter();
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
    return !(
      this.props.ivrPassword1 &&
      this.props.ivrPassword2 &&
      this.props.ivrPassword3 &&
      this.props.ivrPassword4 &&
      this.props.wOneTimePassword
    );
  };

  handleSubmitSunTripTG = event => {
    event.preventDefault();
    if (this.props.confirmPW === this.props.validationCode) {
      this.props.setValidationCodeMsg("");
      let { requestId, sys_source } = queryString.parse(
        this.props.location.search
      );

      const params = {
        sys_source,
        requestId,
        wOneTimePassword: this.props.wOneTimePassword
      };
      this.props.PostVerify(params);
    } else {
      this.props.setValidationCodeMsg("驗證密碼不正確");
    }
  };

  handleSubmitSun = event => {
    event.preventDefault();
    let { requestId, sys_source } = queryString.parse(
      this.props.location.search
    );
    const {
      ivrPassword1,
      ivrPassword2,
      ivrPassword3,
      ivrPassword4,
      wOneTimePassword
    } = this.props;
    const params = {
      wOneTimePassword,
      ivrPassword1,
      ivrPassword2,
      ivrPassword3,
      ivrPassword4,
      sys_source,
      requestId
    };
    this.props.PostVerify(params);
  };

  randomString = (length, chars) => {
    var result = "";
    for (var i = length; i > 0; --i)
      result += chars[Math.round(Math.random() * (chars.length - 1))];
    return result;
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

  genValidationCode = () => {
    let validationCode = this.randomString(
      5,
      "123456789ABCDEFGHIJKLMNPQRSTUVWXYZ"
    );
    this.props.setValidationCode(validationCode);
  };

  genValidationCodeImg = () => {
    let tCtx;
    if (this.refs.textCanvas1) {
      tCtx = this.refs.textCanvas1.getContext("2d");
      //imageElem = document.getElementById("image");

      //var width = imageElem.clientWidth;
      //var height = imageElem.clientHeight;

      var width = 300;
      var height = 150;

      //abcdefghijklmnopqrstuvwxyz //except 0 and O
      var text = this.props.validationCode;
      //$("#valnumber").val(text);

      tCtx.beginPath();
      tCtx.rect(0, 0, width, height);
      tCtx.fillStyle = "#2e2e2e";
      tCtx.fill();

      tCtx.fillStyle = "white";
      //tCtx.font = "italic 20pt Courier";
      tCtx.textAlign = "center";
      tCtx.font = "50pt myFont";
      tCtx.fillText(text, width / 2, height / 1.5);

      //imageElem.src = tCtx.canvas.toDataURL();
      return tCtx.canvas.toDataURL();
    } else {
      return null;
    }
  };

  checkprocessstate = () => {
    switch (this.props.PostVerifyStore.processState) {
      case 1:
        return <PaymentProcess />;
      case 2:
      case 3:
        return "";
      default:
        if (this.props.SubmitExpenseStore.amount) {
          return (
            <SubmitExpense
              onChange={this.handleInputChange}
              currency={this.props.SubmitExpenseStore.currency}
              amount={this.props.SubmitExpenseStore.amount}
              ivrpwd={this.props.SubmitExpenseStore.ivrpwd}
              onSubmit={this.handleSubmit}
            />
          );
        } else {
          return <Loading />;
        }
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
          submitData={this.props.PostVerify}
          verifyResult={this.props.PostVerifyStore}
          successurl={successurl}
          failurl={failurl}
          sys_source={sys_source}
          resetOTPResult={this.props.SetResetOTP}
          expireTimeCounter={this.props.counter}
          refreshValidationCode={this.genValidationCode}
          validationCodeImg={this.genValidationCodeImg()}
          validationCodeMsg={this.props.validationCodeMsg}
          fieldChange={this.handleFieldChange}
          resetOTP={this.resetOTP}
          handleSubmit={this.handleSubmitSunTripTG}
          hideAlert={this.props.hideAlert}
          showAlert={this.props.showAlert}
          showAlertFlag={this.props.showAlertFlag}
          history={this.props.history}
          resetButtonContent={this.generateResetButtonContent()}
        />
      );
    } else if (sys_source === "BTM") {
      contentComponent=<this.checkprocessstate />;
    } else {
      contentComponent = (
        <Sun
          requestId={requestId}
          verifyDigits={verify_digits}
          langCode={lang_code}
          scRemark={scRemark}
          verifyResult={this.props.PostVerifyStore}
          successurl={successurl}
          sys_source={sys_source}
          convertExpiredTime={this.convertExpiredTime()}
          fieldChange={this.handleFieldChange}
          isDisableSubmit={this.isDisableSubmit()}
          handleSubmit={this.handleSubmitSun}
          hideAlert={this.props.hideAlert}
          showAlert={this.props.showAlert}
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
    GetRequestIDRemainTime,
    SetResetOTP,
    counter,
    counterID,
    wOneTimePassword,
    confirmPW,
    validationCode,
    validationCodeMsg,
    showAlertFlag,
    ivrPassword1,
    ivrPassword2,
    ivrPassword3,
    ivrPassword4
  } = state.SunFinancialStore;
  const PostVerifyStore = state.PostVerifyStore;
  return {
    GetRequestIDRemainTime,
    SetResetOTP,
    counter,
    counterID,
    PostVerifyStore,
    wOneTimePassword,
    confirmPW,
    validationCode,
    validationCodeMsg,
    showAlertFlag,
    ivrPassword1,
    ivrPassword2,
    ivrPassword3,
    ivrPassword4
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
    setValidationCode: code => {
      dispatch(setValidationCode(code));
    },
    setFieldValue: (fieldName, value) => {
      dispatch(setFieldValue(fieldName, value));
    },
    showAlert: () => {
      dispatch(showAlert());
    },
    hideAlert: () => {
      dispatch(hideAlert());
    },
    setValidationCodeMsg: value => {
      dispatch(setValidationCodeMsg(value));
    }
  };
}

// We are using `connect` function to wrap our component with special component, which will provide to container all needed data.
export default connect(
  mapStateToProps,
  mapDispatchToProps
)(SunFinancialIVR);
