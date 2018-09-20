import React, { Component } from "react";
import { IconContext } from "react-icons";
import { FaSync } from "react-icons/fa";
import strings from "../constants/lang";
import AlertConfirm from "./AlertConfirm/AlertConfirm";
import PropTypes from "prop-types";

export default class SunTripOrTG extends Component {
  constructor(props) {
    super(props);
    this.state = {
      validationCode: null,
      validationCodeErrorMsg: "",
      wOneTimePassword: "",
      returnedMsg: null,
      isHideAlertConfirm: true
    };
  }

  randomString = (length, chars) => {
    var result = "";
    for (var i = length; i > 0; --i)
      result += chars[Math.round(Math.random() * (chars.length - 1))];
    return result;
  };

  handleSubmit = e => {
    e.preventDefault();
    //check if validation code is correct first
    if (
      this.state.validationCode !== document.getElementById("confirmPW").value
    ) {
      this.setState({ validationCodeErrorMsg: "驗證密碼不正確" });
    } else {
      this.setState({ validationCodeErrorMsg: "" });
      const { wOneTimePassword } = this.state;
      let postVerifyDataParams = {
        wOneTimePassword: wOneTimePassword,
        sys_source: this.props.sys_source,
        requestId: this.props.requestId
      };

      this.props.submitData(postVerifyDataParams);
    }
  };

  /*Update textbox value to state*/
  updateState = e => {
    let value = e.target.value;
    this.setState({ [e.target.name]: value });
  };

  handleFocus = e => {
    e.target.select();
  };

  hideAlertBox = () => {
    this.setState({
      isHideAlertConfirm: true,
      isSubmitting: false
    });
  };

  genValidationCode = () => {
    var tCtx = document.getElementById("textCanvas").getContext("2d"),
      imageElem = document.getElementById("image");

    //var width = imageElem.clientWidth;
    //var height = imageElem.clientHeight;

    var width = 300;
    var height = 150;

    //console.log(width);
    //console.log(height);

    //abcdefghijklmnopqrstuvwxyz //except 0 and O
    var text = this.randomString(5, "123456789ABCDEFGHIJKLMNPQRSTUVWXYZ");
    //$("#valnumber").val(text);
    this.setState({ validationCode: text });

    tCtx.beginPath();
    tCtx.rect(0, 0, width, height);
    tCtx.fillStyle = "#2e2e2e";
    tCtx.fill();

    tCtx.fillStyle = "white";
    //tCtx.font = "italic 20pt Courier";
    tCtx.textAlign = "center";
    tCtx.font = "50pt myFont";
    tCtx.fillText(text, width / 2, height / 1.5);

    imageElem.src = tCtx.canvas.toDataURL();
    //console.log(imageElem.src);
  };

  generateResetButtonContent=()=>{
    let resetButtonContent;
    if (this.props.expireTimeCounter <= 0) {
      resetButtonContent = "重發短訊動態密碼 ";
    } else {
      let minutes = Math.floor(this.props.expireTimeCounter / 60);
      let seconds = this.props.expireTimeCounter - minutes * 60;
      seconds = seconds < 10 ? "0" + seconds : seconds;
      resetButtonContent = `重發短訊動態密碼 (${minutes}:${seconds})`;
    }
    return resetButtonContent;
  }

  resetOTP = e => {
    e.preventDefault();
    let resetParams = { requestId: this.props.requestId, sys_source: this.props.sys_source };
    this.props.resetOTP(resetParams);
  };


  componentDidMount() {
    document.fonts.load("50pt myFont").then(this.genValidationCode);
  }

  componentDidUpdate(prevProps, prevState) {
    
    //Show alert after receiving response
    if(!this.props.verifyResult.isPosting){
      if (this.props.verifyResult.isSuccess) {
        if (prevProps.verifyResult.response !== this.props.verifyResult.response) {
          if (this.props.verifyResult.response.wMsgNo !== "0") {
            strings.setLanguage("zh-TW");
            if (strings[this.props.verifyResult.response.wMsgNo] !== undefined) {
              this.setState({
                returnedMsg:
                  strings[this.props.verifyResult.response.wMsgNo]
              });
            } else {
              window.location.replace(this.props.failurl);
            }
          } else {
            window.location.replace(this.props.successurl);
          }
        }
      }
    }

    //Alert box which indidcates whether the OTP is successfully reset.
    if (this.props.resetOTPResult.response || this.props.resetOTPResult.error != null) {
      if (prevProps.resetOTPResult.response !== this.props.resetOTPResult.response || prevProps.resetOTPResult.error !== this.props.resetOTPResult.error) {
        this.setState({ isHideAlertConfirm: false });
      }
    }
  }

  render() {   
    return (
      <React.Fragment>
        <form noValidate onSubmit={this.handleSubmit}>
          <div className="wrapper col-12">
            <div className="title" style={{ marginBottom: "1%" }}>
              動態密碼已發送至閣下所登記之手機，請輸入：
            </div>
          </div>
          <div className="wrapper col-12">
            <div className="title">
              ( 短訊序號：
              {this.props.requestId.substr(
                6,
                this.props.requestId.length - 6
              )}{" "}
              )
            </div>
          </div>
          <div className="form-group row col-12 inputDiv">
            <table className="col-4">
              <tbody>
                <tr>
                  <th>動態密碼:</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="wOneTimePassword"
              name="wOneTimePassword"
              type="password"
              value={this.state.wOneTimePassword}
              onChange={this.updateState}
              onFocus={this.handleFocus}
            />
          </div>
          <div className="form-group row col-12 valDiv">
            <div className="col-4" />
            <div className="col-7 valClass">
              {/* @Html.ValidationMessage("wOneTimePassword", new { @class = "" }) */}
            </div>
          </div>
          <div className="form-group row col-12 inputDiv">
            <table className="col-4">
              <tbody>
                <tr>
                  <th>驗證密碼:</th>
                </tr>
              </tbody>
            </table>

            <input
              className="col-4 inputClass"
              id="confirmPW"
              name="confirmPW"
            />
            <img className="col-3" id="image" alt="Generating validation code"/>
            <canvas id="textCanvas" />
            <button
              type="button"
              className="col-1"
              id="Refresh"
              onClick={this.genValidationCode}
            >
              <IconContext.Provider value={{ color: "white", size: "1.2em" }}>
                <div style={{
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "center"}}>
                  <FaSync />
                </div>
              </IconContext.Provider>
            </button>
          </div>
          <div className="form-group row col-12 valDiv">
            <div className="col-4" />
            <div className="col-7 valClass">
              {this.state.validationCodeErrorMsg && (
                <span
                  class="field-validation-error "
                  className="remark"
                  data-valmsg-for="confirmPW"
                  data-valmsg-replace="true"
                >
                  {this.state.validationCodeErrorMsg}
                </span>
              )}
            </div>
          </div>
          <div className="wrapper col-12">
            <input
              type="button"
              className="col-12 myButtonStyle"
              style={{ marginTop: "0px" }}            
              id="pwbutton"
              disabled={this.props.expireTimeCounter > 0}
              value={this.generateResetButtonContent()}
              onClick={this.resetOTP}
            />
          </div>
          <div className="wrapper col-12">
            <input type="submit" value="確定" className="myButtonStyle" />
          </div>
          <div className="form-group row col-xs-12 resultDiv">
            <div className="col-xs-11 valClass">{this.state.returnedMsg}</div>
          </div>
          {!this.state.isHideAlertConfirm && (
            <AlertConfirm
              onClickConfirm={this.hideAlertBox}          
              body={this.props.resetOTPResult.isSuccess?(this.props.resetOTPResult.response.wSuccess === "True" ? "重發成功" : "重發失敗"):"Connection failure"}
            />
          )}
        </form>
      </React.Fragment>
    );
  }
}

SunTripOrTG.propTypes = {  
  requestId: PropTypes.string,
  langCode: PropTypes.oneOf([
    "zh-TW",
    "zh-CN",
    "en-US",
    "ja-JP",
    "ko-KR",
    "th-TH"
  ]),
  scRemark: PropTypes.string,
  sys_source: PropTypes.oneOf(["SUN", "SUNTRIP", "TG"]),
  submitData: PropTypes.func,
  verifyResult: PropTypes.object,
  successurl: PropTypes.string,
  failurl: PropTypes.string,
  expireTimeCounter: PropTypes.number
};