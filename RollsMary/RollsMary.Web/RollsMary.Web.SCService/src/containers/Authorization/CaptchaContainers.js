import React, { Component } from "react";
import { getPrivateKey } from "../../constants/config";
import queryString from "query-string";

import { connect } from "react-redux";
import { JSEncrypt } from "jsencrypt";
import strings from "../../constants/lang";
import SfPageLock from "../../components/PageLock";

import { setFieldValue } from "../../actions/TextServices";
import { pageLock, showAlert, hideAlert } from "../../actions/AlertServices";
import { PostVerify } from "../../actions/PostVerifyServices";
import {
  setValidationCode,
  setValidationCodeMsg
} from "../../actions/CaptchaServices";
import { rtnFail } from "../../utils/apiUtils"
import { PostLog } from "../../actions/LogServices";
import convertSCToken from "../../utils/convertSCToken";

class CaptchaContainers extends Component {
  constructor(props) {
    super(props);
    this.state = { sctoken: "", TheComponent: null };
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

      // if (JSON.parse(uncrypted).sys_function !== "IVR_RESET"){
      //   this.props.pageLock();
      // }

      let params = {
        RequestID: JSON.parse(uncrypted).requestId,
        ProcessID: 'CALL_SCSERVICE',
        QueryStr: JSON.stringify(JSON.parse(uncrypted)) + ' ' + this.props.location.search
      };

      this.props.PostLog(params);

      this.tryLoadingFontAndGenCode();
    } else {
      this.props.pageLock();
    }

    switch (JSON.parse(uncrypted).sys_source) {
      case "SUN":
        import("../../components/SunFinance/Captcha").then(module =>
          this.setState({ TheComponent: module.default })
        );
        break;
      case "SUNTRIP":
      case "TG":
        import("../../components/SunTrip/Captcha").then(module =>
          this.setState({ TheComponent: module.default })
        );
        break;
      default:
        import("../../components/SunFinance/Captcha").then(module =>
          this.setState({ TheComponent: module.default })
        );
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

  tryLoadingFontAndGenCode = () => {
    let loadTimer = setInterval(() => {
      if (document.fonts.check("50pt myFont")) {
        this.genValidationCode();
        clearInterval(loadTimer);
      }
    }, 10);
  };

  handleFieldChange = event => {
    this.props.setFieldValue(event.target.name, event.target.value);
  };

  isDisableSubmit = () => {
    return !this.props.confirmPW;
  };

  handleSubmit = event => {
    event.preventDefault();

    if (this.props.confirmPW === this.props.validationCode) {
      this.props.setValidationCodeMsg("");

      const { requestId, sys_source, sys_function } = this.state.sctoken;

      const { notifyURL } = queryString.parse(this.props.location.search);

      const params = {
        sys_source,
        sys_function,
        requestId,
        notifyURL
      };
      this.props.PostVerify(params);
    } else {
      this.props.setValidationCodeMsg(strings.wrongCapcha);
    }
  };

  randomString = (length, chars) => {
    var result = "";
    for (var i = length; i > 0; --i)
      result += chars[Math.round(Math.random() * (chars.length - 1))];
    return result;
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
      tCtx.fillStyle = "#444444";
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

  render() {
    let {
      requestId,
      sys_source,
      sys_function,
      amount,
      curr_code
    } = this.state.sctoken;

    const params = queryString.parse(this.props.location.search);
    let { lang_code } = params;

    let contentComponent;

    let { TheComponent } = this.state;

    if (
      sys_source === "SUN" ||
      sys_source === "SUNTRIP" ||
      sys_source === "TG"
    ) {
      if (TheComponent) {
        contentComponent = (
          // <SfCaptcha
          //   sys_source={sys_source}
          //   sys_function={sys_function}
          //   requestId={requestId}
          //   langCode={lang_code}
          //   verifyResult={this.props.PostVerifyStore}
          //   fieldChange={this.handleFieldChange}

          //   refreshValidationCode={this.genValidationCode}
          //   validationCodeImg={this.genValidationCodeImg()}
          //   validationCodeMsg={this.props.validationCodeMsg}

          //   isDisableSubmit={this.isDisableSubmit()}
          //   handleSubmit={this.handleSubmit}

          //   msgheader={this.props.msgheader}
          //   msg={this.props.msg}
          //   showAlert={this.props.showAlert}
          //   hideAlert={this.props.hideAlert}
          //   showAlertFlag={this.props.showAlertFlag}
          //   history={this.props.history}

          // />
          <TheComponent
            sys_source={sys_source}
            sys_function={sys_function}
            requestId={requestId}
            amount={amount}
            curr_code={curr_code}
            langCode={lang_code}
            verifyResult={this.props.PostVerifyStore}
            fieldChange={this.handleFieldChange}
            refreshValidationCode={this.genValidationCode}
            validationCodeImg={this.genValidationCodeImg()}
            validationCodeMsg={this.props.validationCodeMsg}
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
      }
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
  const { confirmPW } = state.TextStore;
  const { pagelock, msgheader, msg, showAlertFlag } = state.AlertStore;
  const PostVerifyStore = state.PostVerifyStore;

  const { validationCode, validationCodeMsg } = state.CAPTCHAStore;

  return {
    PostVerifyStore,

    pagelock,
    msgheader,
    msg,
    showAlertFlag,

    confirmPW,
    validationCode,
    validationCodeMsg
  };
}

function mapDispatchToProps(dispatch) {
  return {
    PostLog: params => {
      dispatch(PostLog(params));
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
    setValidationCode: code => {
      dispatch(setValidationCode(code));
    },
    setValidationCodeMsg: value => {
      dispatch(setValidationCodeMsg(value));
    }
  };
}

export default connect(
  mapStateToProps,
  mapDispatchToProps
)(CaptchaContainers);
