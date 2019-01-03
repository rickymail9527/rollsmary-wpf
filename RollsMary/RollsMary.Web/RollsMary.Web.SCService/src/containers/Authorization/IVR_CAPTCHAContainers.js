import React, { Component } from "react";
import { getPrivateKey } from "../../constants/config";
import queryString from "query-string";
import "../../scss/SunFinance.css";
import { connect } from "react-redux";
import { JSEncrypt } from "jsencrypt";

// import ST_IVR_CAPTCHA from "../../components/SunTrip/IVR_CAPTCHA";
import SF_IVR_CAPTCHA from "../../components/SunFinance/IVR_CAPTCHA";

import { setFieldValue } from "../../actions/TextServices"
import { showAlert, hideAlert, } from "../../actions/AlertServices"
import { PostVerify } from "../../actions/PostVerifyServices";
import { setValidationCode, setValidationCodeMsg } from "../../actions/CAPTCHAServices";


class IVR_CAPTCHAContainers extends Component {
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

      console.log(JSON.parse(uncrypted))
      console.log("=======================")
    }
    else {
    }

    document.fonts.load("50pt myFont");
    this.genValidationCode();
  }

  handleFieldChange = event => {
    this.props.setFieldValue(event.target.name, event.target.value);
  };

  isDisableSubmit = () => {
    return (
      !(this.props.ivrPassword1 &&
      this.props.ivrPassword2 &&
      this.props.ivrPassword3 &&
      this.props.ivrPassword4 &&
      this.props.confirmPW)
    );
  };

  handleSubmit = event => {
    event.preventDefault();

    if (this.props.confirmPW === this.props.validationCode) {
      this.props.setValidationCodeMsg("");

      const {
        ivrPassword1,
        ivrPassword2,
        ivrPassword3,
        ivrPassword4,
      } = this.props;
  
      const{
        requestId,
        sys_source
      } = this.state.sctoken
  
      const params  = {
        ivrPassword1,
        ivrPassword2,
        ivrPassword3,
        ivrPassword4,
        sys_source,
        requestId
      };
      this.props.PostVerify(params);
    } else {
      this.props.setValidationCodeMsg("驗證密碼不正確");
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

  render() {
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
        <SF_IVR_CAPTCHA
          sys_source={sys_source}
          requestId={requestId}
          verifyDigits={verify_digits}
          langCode={lang_code}
          verifyResult={this.props.PostVerifyStore}
          fieldChange={this.handleFieldChange}

          refreshValidationCode={this.genValidationCode}       
          validationCodeImg={this.genValidationCodeImg()}  
          validationCodeMsg={this.props.validationCodeMsg}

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
      //   <ST_IVR_CAPTCHA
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
    ivrPassword1,
    ivrPassword2,
    ivrPassword3,
    ivrPassword4,
    confirmPW,
  } = state.TextStore;
  const { showAlertFlag } = state.AlertStore;
  const PostVerifyStore = state.PostVerifyStore;

  const {     
    validationCode,
    validationCodeMsg,
  } = state.CAPTCHAStore;

  return {
    PostVerifyStore,
    
    showAlertFlag,

    ivrPassword1,
    ivrPassword2,
    ivrPassword3,
    ivrPassword4,
    confirmPW,
    validationCode,
    validationCodeMsg,
  };
}

function mapDispatchToProps(dispatch) {
  return {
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
)(IVR_CAPTCHAContainers);
