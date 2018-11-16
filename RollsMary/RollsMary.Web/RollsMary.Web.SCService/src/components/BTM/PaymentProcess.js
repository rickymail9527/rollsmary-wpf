import React, { Component } from "react";
import { Button,  Form } from "reactstrap";
import buttonImg from "./image/button.png";

class PaymentProcess extends Component {
  handleCancel = e => {
    e.preventDefault();

    const { onCancel } = this.props;
    if (onCancel) {
      onCancel();
    }
  };
  
  render() {
    const { style, status } = this.props;
    let FontStyle = style === "BTM" ? "" : "fontWhite";
    switch(status){
      //Success
      case 2:
        return (
          <div className={`${style}Bg h-100 d-flex flex-column justify-content-center`}>
              <span className={`${FontStyle} SubmitProcessString`} >
                交易成功              
              </span>

              {style === "BTM" && (
                <div>
                  <Button
                    color="primary"
                    className="margin-confirm-button"
                    size="lg"
                    block
                    value="cancel"                   
                    onClick={this.handleCancel}
                    style={{ letterSpacing: "15px" }}
                  >
                    確定
                  </Button>
                </div>
              )}

              {style === "SunFinancial" && (
                <div>
                  <div style={{ position: "relative" }}>
                    <input
                      type="image"
                      src={buttonImg}
                      style={{ width: "100%" }}
                      onClick={this.handleCancel}
                    />
                    <span className="fontWhite buttonFont"> 確定</span>
                  </div>
                </div>
              )}
          </div>
        );
      break;
      //Fail
      case 3:
        return (
          <div className={`${style}Bg h-100 d-flex flex-column justify-content-center`}>
              <span className={`${FontStyle} SubmitProcessString`}>
                交易失敗              
              </span>

              {style === "BTM" && (
                <div>
                  <Button
                    color="primary"
                    className="margin-confirm-button"
                    size="lg"
                    block
                    value="cancel"                   
                    onClick={this.handleCancel}
                    style={{ letterSpacing: "15px" }}
                  >
                    取消
                  </Button>
                </div>
              )}

              {style === "SunFinancial" && (
                <div>
                  <div style={{ position: "relative" }}>
                    <input
                      type="image"
                      src={buttonImg}
                      style={{ width: "100%" }}
                      onClick={this.handleCancel}
                    />
                    <span className="fontWhite buttonFont"> 取消</span>
                  </div>
                </div>
              )}
          </div>
        );
      break;
      //in progress
      case 1:
      default:
        return (
          <div className={`${style}Bg h-100`}>
              <span className={`${FontStyle} SubmitProcessString centered`}>
                交易進行中，請稍候 <br />
                請勿退出此頁面
              </span>
          </div>
        );
    }
  }
}

export default PaymentProcess;