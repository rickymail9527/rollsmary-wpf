import React, { Component } from "react";
import { IconContext } from "react-icons";
import { FaSync } from "react-icons/fa";
import strings from "../../constants/lang";
import AlertConfirm from "../AlertConfirm/AlertConfirm";
import PropTypes from "prop-types";

export default class SunTripOrTG extends Component {
  componentDidMount() {
    strings.setLanguage("zh-TW");
  }

  componentDidUpdate(prevProps, prevState) {
    if (
      this.props.verifyResult.processState === 2 &&
      this.props.verifyResult.response.wSuccess
    ) {
      this.props.history.push(this.props.successurl);
    }

    if (this.props.verifyResult.processState === 3) {
      if (strings[this.props.verifyResult.error.wMsgNo] === undefined) {
        this.props.history.push(this.props.failurl);
      }
    }

    //Alert box which indidcates whether the OTP is successfully reset.
    if (
      prevProps.resetOTPResult !== this.props.resetOTPResult &&
      !this.props.resetOTPResult.isPosting
    ) {
      this.props.showAlert();
    }
  }

  render() {
    let errorMsg;
    if (this.props.verifyResult.error) {
      errorMsg =
        strings[this.props.verifyResult.error.wMsgNo] === undefined
          ? ""
          : strings[this.props.verifyResult.error.wMsgNo];
    }

    return (
      <React.Fragment>
        <form noValidate onSubmit={this.props.handleSubmit}>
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
              autoComplete="off"
              id="wOneTimePassword"
              name="wOneTimePassword"
              type="password"
              onChange={this.props.fieldChange}
              onFocus={(e)=>e.target.select()}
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
              onChange={this.props.fieldChange}
            />
            <canvas id="textCanvas" ref="textCanvas" />
            <img
              className="col-3"
              id="image"
              alt="Generating validation code"
              src={this.props.validationCodeImg}
            />
            <button
              type="button"
              className="col-1"
              id="Refresh"
              onClick={() => this.props.refreshValidationCode()}
            >
              <IconContext.Provider value={{ color: "white", size: "1.2em" }}>
                <div
                  style={{
                    display: "flex",
                    alignItems: "center",
                    justifyContent: "center"
                  }}
                >
                  <FaSync />
                </div>
              </IconContext.Provider>
            </button>
          </div>
          
          <div className="form-group row col-12 valDiv">
            <div className="col-4" />
            <div className="col-7 valClass">
              {!this.props.checkedValidationCode && (
                <span
                  className="field-validation-error "
                  data-valmsg-for="confirmPW"
                  data-valmsg-replace="true"
                >
                  {this.props.validationCodeMsg}
                </span>
              )}
            </div>
          </div>
          
          <div className="wrapper col-12">
            <input
              autoComplete="off"
              type="button"
              className="col-12 myButtonStyle"
              style={{ marginTop: "0px" }}
              id="pwbutton"
              disabled={this.props.expireTimeCounter > 0}
              value={this.props.resetButtonContent}
              onClick={this.props.resetOTP}
            />
          </div>
          <div className="wrapper col-12">
            <input type="submit" value="確定" className="myButtonStyle" />
          </div>
          <div className="form-group row col-xs-12 resultDiv">
            <div className="col-xs-11 valClass">{errorMsg}</div>
          </div>
          {this.props.showAlertFlag && (
            <AlertConfirm
              onClickConfirm={this.props.hideAlert}
              body={
                this.props.resetOTPResult.isSuccess ? "重發成功" : "重發失敗"
              }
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
