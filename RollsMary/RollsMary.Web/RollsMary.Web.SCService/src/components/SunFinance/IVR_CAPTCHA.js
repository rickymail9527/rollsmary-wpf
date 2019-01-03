import React, { Component } from "react";
import { IconContext } from "react-icons";
import { FaSync } from "react-icons/fa";
import PropTypes from "prop-types";
import strings from "../../constants/lang";
import AlertConfirm from "../AlertConfirm/AlertConfirm";

export default class IVR_CAPTCHA extends Component {

  componentDidUpdate(prevProps, prevState) {
    if (
      this.props.verifyResult.processState === 2 &&
      this.props.verifyResult.response.wSuccess
    ) {
      this.props.history.push(this.props.successurl);
    }

    if (
      prevProps.verifyResult !== this.props.verifyResult &&
      this.props.verifyResult.processState === 3
    ) {
      this.props.showAlert();
    }
  }

  /*Covert verify digit field name according to lang_code */
  getDigit = number => {
    let digits = this.props.verifyDigits.split("-");
    if (digits.length < 4) {
      return "";
    } else {
      switch (this.props.langCode) {
        case "zh-TW":
          return "第" + digits[number] + "個位:";
        case "zh-CN":
          return "第" + digits[number] + "个位:";
        case "en-US":
          if (digits[number] === "1") {
            return digits[number] + "st digit:";
          } else if (digits[number] === "2") {
            return digits[number] + "nd digit:";
          } else if (digits[number] === "3") {
            return digits[number] + "rd digit:";
          } else {
            return digits[number] + "th digit:";
          }
        case "ja_JP":
          return "第" + digits[number] + "ケタ目:";
        case "ko-KR":
          return "第" + digits[number] + "번째 자리:";
        case "th-TH":
          return "หลักที่ " + digits[number] + ":";
        default:
          return "第" + digits[number] + "個位:";
      }
    }
  };

  handleFocus = e => {
    e.target.select();
  };

  getAlertMsgTitle = () => {
    switch (this.props.verifyResult.error.wMsgNo) {
      case "10000026":
      case "10005002":
      case "10000027":
      case "10005003":
      case "10016011":
        return strings.av_title;
      default:
        return "";
    }
  };

  getAlertMsgBody = () => {
    if (strings[this.props.verifyResult.error.wMsgNo] === undefined) {
      return strings.av_title + " " + this.props.verifyResult.error.wMsgNo;
    } else {
      return strings[this.props.verifyResult.error.wMsgNo];
    }
  };

  render() {

    strings.setLanguage(this.props.langCode);

    return (
      <React.Fragment>
        <form noValidate onSubmit={this.props.handleSubmit}>
          {/* <div
            className="lwrapper col-xs-12"
            style={{ visibility: this.props.scRemark ? "visible" : "hidden" }}
          >
            <div className="title title_margin">
              <div id="SCRemark" />
            </div>
          </div> */}


          <div className="lwrapper col-12">
            <div className="title">{strings.subtitle}</div>
          </div>

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th>{this.getDigit(0)}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="ivrPassword1"
              name="ivrPassword1"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              type="password"
              maxLength="1"
              pattern="[0-9]*"
              autoComplete="off"
            />
          </div>

          <div className="form-group row col-12 valDivSun">
            <div className="col-4" />
            <div className="col-7 valClass">
              {/* @Html.ValidationMessage("ivrPassword1", new { @class = "" }) */}
            </div>
          </div>

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th>{this.getDigit(1)}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="ivrPassword2"
              name="ivrPassword2"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              type="password"
              maxLength="1"
              pattern="[0-9]*"
              autoComplete="off"
            />
          </div>

          <div className="form-group row col-12 valDivSun">
            <div className="col-4" />
            <div className="col-7 valClass">
              {/* @Html.ValidationMessage("ivrPassword2", new { @class = "" }) */}
            </div>
          </div>

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th> {this.getDigit(2)}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="ivrPassword3"
              name="ivrPassword3"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              type="password"
              maxLength="1"
              pattern="[0-9]*"
              autoComplete="off"
            />
          </div>

          <div className="form-group row col-12 valDivSun">
            <div className="col-4" />
            <div className="col-7 valClass">
              {/* @Html.ValidationMessage("ivrPassword3", new { @class = "" }) */}
            </div>
          </div>

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th>{this.getDigit(3)}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="ivrPassword4"
              name="ivrPassword4"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              type="password"
              maxLength="1"
              pattern="[0-9]*"
              autoComplete="off"
            />
          </div>

          <div className="form-group row col-12 valDivSun">
            <div className="col-4" />
            <div className="col-7 valClass">
              {/* @Html.ValidationMessage("ivrPassword4", new { @class = "" }) */}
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
          
          <div className="form-group row col-12 valDivSun">
            <div className="col-4" />
            <div className="col-7 valClass">
              {/* @Html.ValidationMessage("ivrPassword3", new { @class = "" }) */}
            </div>
          </div>

          <div className="wrapper col-12">
            <input
              type="submit"
              value={strings.confirm}
              className="myButtonStyle"
              id="SunButton"
              disabled={this.props.isDisableSubmit}
            />
          </div>
          <div className="clearfix" />
        </form>

        {this.props.showAlertFlag && (
          <AlertConfirm
            onClickConfirm={this.props.hideAlert}
            header={this.getAlertMsgTitle()}
            body={this.getAlertMsgBody()}
          />
        )}
      </React.Fragment>
    );
  }
}

IVR_CAPTCHA.propTypes = {
  requestId: PropTypes.string.isRequired,
  verifyDigits: PropTypes.string.isRequired,
  langCode: PropTypes.oneOf([
    "zh-TW",
    "zh-CN",
    "en-US",
    "ja-JP",
    "ko-KR",
    "th-TH"
  ]).isRequired,
  verifyResult: PropTypes.object.isRequired,
  sys_source: PropTypes.oneOf(["SUN", "SUNTRIP", "TG"]).isRequired,
  fieldChange: PropTypes.func.isRequired,
  isDisableSubmit: PropTypes.bool.isRequired,
  handleSubmit: PropTypes.func.isRequired,
  hideAlert:PropTypes.func.isRequired,
  showAlert:PropTypes.func.isRequired,
  showAlertFlag:PropTypes.bool.isRequired,
  history:PropTypes.object.isRequired
};
