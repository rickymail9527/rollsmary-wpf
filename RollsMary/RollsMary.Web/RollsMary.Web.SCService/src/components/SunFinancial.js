import React, { Component } from "react";
import PropTypes from "prop-types";
import strings from "../../constants/lang";
import HtmlToReact from "html-to-react";
import ReactDOM from "react-dom";
import AlertConfirm from "../AlertConfirm/AlertConfirm";

export default class Sun extends Component {
  constructor(props) {
    super(props);

    this.state = {
      ivrPassword1: "",
      ivrPassword2: "",
      ivrPassword3: "",
      ivrPassword4: "",
      wOneTimePassword: "",
      isSubmitting: false,
      disableConfirm: true,    
      isHideAlertConfirm: true,
    };
  }

  componentDidMount() {
    let scRemarkParse = this.props.scRemark;
    if (scRemarkParse.length !== 0) {
      if (scRemarkParse.includes("\\r\\n")) {
        scRemarkParse = scRemarkParse.replace("\\r\\n", "<br/>");
      }
      if (scRemarkParse.includes("123")) {
        scRemarkParse = scRemarkParse.replace("\\r", "<br/>");
      }
      if (scRemarkParse.includes("\\n")) {
        scRemarkParse = scRemarkParse.replace("\\n", "<br/>");
      }
    }
    var htmlToReactParser = new HtmlToReact.Parser();
    var reactElement = htmlToReactParser.parse(scRemarkParse);
    ReactDOM.render(reactElement, document.getElementById("SCRemark"));

  }

  componentDidUpdate(prevProps, prevState) {
    //For checking if the confirm button should be enabled
    if (prevState.disableConfirm === true && this.state.isSubmitting === false) {
      //console.log(this.state);
      var isDisabled =
        this.state.ivrPassword1 &&
        this.state.ivrPassword2 &&
        this.state.ivrPassword3 &&
        this.state.ivrPassword4 &&
        this.state.wOneTimePassword
          ? false
          : true;
      if (isDisabled !== this.state.disableConfirm) {
        this.setState({ disableConfirm: isDisabled });
      }
    }

    if(!this.props.verifyResult.isPosting){
      if(this.props.verifyResult.isSuccess){
        if (prevProps.verifyResult.response !== this.props.verifyResult.response) {
          /*
          MsgNo == 0 indicates the validation process is success, the applicaiton will be redirected to successurl
          */
          if (this.props.verifyResult.response.wMsgNo !== "0") {
            this.setState({
              isHideAlertConfirm: false
            });
          } else {
            window.location.replace(this.props.successurl);
          }
        }
      }else if(prevProps.verifyResult.isSuccess !== this.props.verifyResult.isSuccess){
          this.setState({
            isHideAlertConfirm: false
          });
      } 
    }
  }

  /*Update textbox value to state*/
  updateState = e => {
    let value = e.target.value;
    this.setState({ [e.target.name]: value });
  };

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

  handleSubmit = e => {
    e.preventDefault();
    this.setState({ disableConfirm: true, isSubmitting: true });
    const {
      ivrPassword1,
      ivrPassword2,
      ivrPassword3,
      ivrPassword4,
      wOneTimePassword
    } = this.state;
    let postVerifyDataParams = {
      wOneTimePassword: wOneTimePassword,
      ivrPassword1: ivrPassword1,
      ivrPassword2: ivrPassword2,
      ivrPassword3: ivrPassword3,
      ivrPassword4: ivrPassword4,
      sys_source: this.props.sys_source,
      requestId: this.props.requestId
    };
    this.props.submitData(postVerifyDataParams);
  };

  hideAlertBox = () => {
    this.setState({
      isHideAlertConfirm: true,
      isSubmitting: false
    });
  };

  getAlertMsgTitle = () => {
    if(this.props.verifyResult.isSuccess){
      switch (this.props.verifyResult.response.wMsgNo) {
        case "10000026":
        case "10005002":
        case "10000027":
        case "10005003":
        case "10016011":
          return strings.av_title;
        default:
          return "";
      }
    }
      return "";
  }

  getAlertMsgBody = () => {
    console.log("this.props.verifyResult.isSuccess");
    console.log(this.props.verifyResult.isSuccess);
    if(!this.props.verifyResult.isPosting){
      if(this.props.verifyResult.isSuccess){
        if (strings[this.props.verifyResult.response.wMsgNo] === undefined) {
          console.log(this.props.verifyResult.response.wMsgNo);
          return strings.av_title + " " + this.props.verifyResult.response.wMsgNo;
        } else {
          console.log(this.props.verifyResult.response.wMsgNo);
          return strings[this.props.verifyResult.response.wMsgNo];
        }
      }else{
        console.log("Connection failure");
        return "Connection failure";
      }
    }

  }

  convertExpiredTime = time => {
    if(time===null){
      return "";
    }else if (time > 0) {
      switch (this.props.langCode) {
        case "zh-TW":
          return `(短訊動態密碼在 ${time} 秒後失效)`;
        case "zh-CN":
          return `(短讯动态密码在 ${time} 秒后失效`;
        case "en-US":
          return `(The SMS dynamic password will expire in  ${time} seconds)`;
        case "ja-JP":
          return `(SMSワンタイムパスワードは ${time} 秒後に失効します)`; 
        case "ko-KR": 
          return `(SMS 동태 암호는 ${time} 초 후에 효력이 상실됩니다)`;
        case "th-TH":
          return `(รหัสผ่านใหม่ SMS จะหมดเวลาหลัง ${time} วินาที)`;
        default:
          return `(短訊動態密碼在 ${time} 秒後失效)`;
      }
    } else {  
      return strings.OTP_Expired;
    }
    
  };

  render() {
    strings.setLanguage(this.props.langCode);

    return (
      <React.Fragment>
        <form noValidate onSubmit={this.handleSubmit}>
          <div
            className="lwrapper col-xs-12"
            style={{ visibility: this.props.scRemark ? "visible" : "hidden" }}
          >
            <div className="title title_margin">
              <div id="SCRemark" />
            </div>
          </div>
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
              onChange={this.updateState}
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
              onChange={this.updateState}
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
              onChange={this.updateState}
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
              onChange={this.updateState}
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

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th>{strings.subtitle1}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="wOneTimePassword"
              name="wOneTimePassword"
              onFocus={this.handleFocus}
              onChange={this.updateState}
              type="password"
              pattern="[0-9]*"
              autoComplete="off"
              value={this.state.wOneTimePassword}
            />
          </div>

          <div className="form-group row col-12 valDiv ">
            <div className="col-4" />
            <div className="col-7 valClass ">
              <span id="valText" className="remark">
                {this.convertExpiredTime(this.props.expireTimeCounter)}
                <br />
                {strings.msg}
                {this.props.requestId}
              </span>
            </div>
          </div>

          <div className="wrapper col-12">
            <input
              type="submit"
              value={strings.confirm}
              className="myButtonStyle"
              id="SunButton"
              disabled={this.state.disableConfirm}
            />
          </div>
          <div className="clearfix" />
        </form>
        
        {!this.state.isHideAlertConfirm && (
          <AlertConfirm
            onClickConfirm={this.hideAlertBox}
            header={this.getAlertMsgTitle()}
            body={this.getAlertMsgBody()}
          />
        )}
      </React.Fragment>
    );
  }
}

Sun.propTypes = {  
  verifyDigits: PropTypes.string.isRequired,
  requestId: PropTypes.string.isRequired,
  langCode: PropTypes.oneOf([
    "zh-TW",
    "zh-CN",
    "en-US",
    "ja-JP",
    "ko-KR",
    "th-TH"
  ]).isRequired,
  scRemark: PropTypes.string,
  sys_source: PropTypes.oneOf(["SUN", "SUNTRIP", "TG"]).isRequired,
  submitData: PropTypes.func.isRequired,
  verifyResult: PropTypes.object.isRequired,
  successurl: PropTypes.string.isRequired,
  failurl: PropTypes.string.isRequired,
  expireTimeCounter: PropTypes.number
};