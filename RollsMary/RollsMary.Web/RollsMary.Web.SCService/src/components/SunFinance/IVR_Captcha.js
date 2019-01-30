import React, { Component } from "react";
import { IconContext } from "react-icons";
import { FaSync } from "react-icons/fa";
import PropTypes from "prop-types";
import "../../scss/SunFinance.css";
import strings from "../../constants/lang";
import AlertConfirm from "../AlertConfirm/AlertConfirm";
import convertToWords from "../../utils/convertNumToWords";
import Loading from "../../components/Loading";

export default class IVR_Captcha extends Component {
  componentDidUpdate(prevProps, prevState) {
    if (
      this.props.verifyResult.processState === 2 &&
      this.props.verifyResult.response.wSuccess
    ) {
      // this.props.history.push(this.props.successurl);
      this.props.showAlert("", strings.success);
    }

    if (
      prevProps.verifyResult !== this.props.verifyResult &&
      this.props.verifyResult.processState === 3
    ) {
      this.props.showAlert(this.getAlertMsgTitle(), this.getAlertMsgBody());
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
          return (
            "第" + convertToWords(digits[number], this.props.langCode) + "個位:"
          );
        case "zh-CN":
          return (
            "第" + convertToWords(digits[number], this.props.langCode) + "个位:"
          );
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
        case "ja-JP":
          return (
            "第" +
            convertToWords(digits[number], this.props.langCode) +
            "ケタ目:"
          );
        case "ko-KR":
          return (
            "第" +
            convertToWords(digits[number], this.props.langCode) +
            "번째 자리:"
          );
        case "th-TH":
          return (
            "หลักที่ " +
            convertToWords(digits[number], this.props.langCode) +
            ":"
          );
        default:
          return (
            "第" + convertToWords(digits[number], this.props.langCode) + "個位:"
          );
      }
    }
  };

  getPlaceholder = num => {
    let placeholder = strings.subtitle + this.getDigit(num);
    return placeholder.slice(0, -1);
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

  getText = (sys_function, textType) => {
    switch (sys_function) {
      case "SETCREDIT":
      case "SET_NOTIFY_DATE":
      case "SET_DNAGENT_PROFILE":
      case "SET_OVERDUE_APPROVAL":
      case "SET_DNAGENT_DEFAULT_SET":
      case "SET_AGENT_CALL_PERIOD":
      case "SET_AGENT_CUST_CREDIT":
        if (textType === "title") {
          return strings.setcredit_title;
        }
        break;
      case "QR_EXPENSE":
        // return (
        //   <div>
        //     {"你正在消費" + "HKD 5000"} <br />
        //     {"確認無誤後, 請輸入交易認證密碼"}
        //   </div>
        // );

        return this.props.curr_code && this.props.amount ? (
          <div>
            {strings.consuming}
            <span className="span-color">
              {" "}
              {`${this.props.curr_code} ${parseInt(
                this.props.amount
              ).toLocaleString("en")}`}{" "}
            </span>
            <br />
            {strings.checkAndInsertVeri}
          </div>
        ) : (
          ""
        );
      default:
        return "";
    }
  };

  render() {
    strings.setLanguage(this.props.langCode);

    return (
      <div style={{ position: "relative" }}>
        <form noValidate onSubmit={this.props.handleSubmit}>
          {/* <div
            className="lwrapper col-xs-12"
            style={{ visibility: this.props.scRemark ? "visible" : "hidden" }}
          >
            <div className="title title_margin">
              <div id="SCRemark" />
            </div>
          </div> */}

          <div className="sc-title-bg sc-title">
            {this.getText(this.props.sys_function, "title")}
          </div>

          <div className="lwrapper col-12">
            <div className="title">{strings.cage_subtitle}</div>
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
              placeholder={this.getPlaceholder(0)}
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
              placeholder={this.getPlaceholder(1)}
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
              placeholder={this.getPlaceholder(2)}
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
              placeholder={this.getPlaceholder(3)}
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
                  <th>{strings.verifyCode}</th>
                </tr>
              </tbody>
            </table>

            <input
              className="col-4 inputClass captcha"
              id="confirmPW"
              name="confirmPW"
              onChange={this.props.fieldChange}
              placeholder={strings.inputVerifyPW}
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

          <div className="wrapper col-*">
            <input
              type="submit"
              value={strings.confirm}
              className="myButtonStyle"
              id="SunButton"
              disabled={this.props.isDisableSubmit}
            />
          </div>
          {this.props.sys_function === "QR_EXPENSE" ? (
            <div className="wrapper col-*">
              <input
                type="button"
                value={strings.cancel}
                className="myButtonStyle"
              />
            </div>
          ) : (
            ""
          )}
          <div className="clearfix" />
        </form>

        {this.props.showAlertFlag && (
          <AlertConfirm
            onClickConfirm={this.props.hideAlert}
            header={this.props.msgheader}
            body={this.props.msg}
          />
        )}

        {this.props.verifyResult.processState === 1 && <Loading />}
      </div>
    );
  }
}

IVR_Captcha.propTypes = {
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

  msgheader: PropTypes.string.isRequired,
  msg: PropTypes.string.isRequired,
  showAlert: PropTypes.func.isRequired,
  hideAlert: PropTypes.func.isRequired,
  showAlertFlag: PropTypes.bool.isRequired,
  history: PropTypes.object.isRequired
};
