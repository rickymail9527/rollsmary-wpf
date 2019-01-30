import React, { Component } from "react";
import { IconContext } from "react-icons";
import { FaSync } from "react-icons/fa";
import PropTypes from "prop-types";
import "../../scss/SunTrip.css";
import strings from "../../constants/lang";
import AlertConfirm from "../AlertConfirm/AlertConfirm";
import Loading from "../../components/Loading";

export default class Captcha extends Component {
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

          <div className="sc-title">
            <span className="custom-span">{strings.totalAmount}</span>
            <br />
            <b className="custom-line-height">
              {`${parseInt(this.props.amount).toLocaleString("en")} 
              ${strings.score}`}
            </b>

            <span className="small-text-span">
              {`${strings.equalTo}${this.props.curr_code} $${
                this.props.amount
              }`}
            </span>
          </div>

          <div className="form-group row col-12 valDivSun">
            <div className="col-4" />
            <div className="col-7 valClass">
              {/* @Html.ValidationMessage("ivrPassword4", new { @class = "" }) */}
            </div>
          </div>

          <div className="form-group row col-12 inputDiv suntrip-captcha-input">
            <input
              className="col-7 offset-1 inputClass st-input"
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
            header={this.props.msgheader}
            body={this.props.msg}
          />
        )}

        {this.props.verifyResult.processState === 1 && <Loading />}
      </div>
    );
  }
}

Captcha.propTypes = {
  requestId: PropTypes.string.isRequired,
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
