import React, { Component } from "react";
import { Button, Input, Form } from "reactstrap";
import PropTypes from "prop-types";
import buttonImg from "./image/button.png";

class SubmitExpense extends Component {
  handleSubmit = e => {
    e.preventDefault();

    const { onSubmit } = this.props;
    if (onSubmit) {
      onSubmit();
    }
  };

  handleCancel = e => {
    e.preventDefault();

    const { onCancel } = this.props;
    if (onCancel) {
      onCancel();
    }
  };

  handleChange = value => {
    const { onChange } = this.props;
    if (onChange) {
      onChange(value.target.name, value.target.value);
    }
  };

  render() {
    const { style } = this.props;
    let ContainerFontStyle = style === "BTM" ? "" : "fontWhite";

    return (
      <div className={`${style}Bg h-100`}>
        <Form className="mx-2 h-100 Container" 
          onSubmit={this.handleSubmit}>
          <div className="d-flex flex-column justify-content-center h-100">
            <p className={`Content-string ${ContainerFontStyle}`}>
              你正在消費{" "}
              <span style={{ color: "#C30000" }}>
                {this.props.currency} {"$"}
                {this.props.amount}
              </span>{" "}
              ,<br />
              確認無誤後，請輸入交易認証密碼
            </p>
            <Input
              type="password"
              name="IVRPwd"
              id="IVR"
              placeholder="請輸入密碼"
              className={`input${style}Style`}
              value={this.props.ivrpwd}
              onChange={this.handleChange}
              autoComplete="off"
            />

            {style === "BTM" && (
              <div>
                <Button
                  color="primary"
                  className="margin-confirm-button"
                  size="lg"
                  block
                  value="submit"
                  style={{ letterSpacing: "15px" }}
                >
                  確定
                </Button>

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
                  />
                  <span className="fontWhite buttonFont">確認</span>
                </div>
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
        </Form>
      </div>
    );
  }
}

SubmitExpense.propTypes = {
  amount: PropTypes.number.isRequired,
  currency: PropTypes.oneOf(["HKD", "CNY"]).isRequired,
  onChange: PropTypes.func.isRequired, //to sync textbox value back to redux store
  onSubmit: PropTypes.func.isRequired, //to inform redux to perform call api action to submit request
  onCancel: PropTypes.func.isRequired //to inform redux to perform call api action to submit request
};
export default SubmitExpense;
