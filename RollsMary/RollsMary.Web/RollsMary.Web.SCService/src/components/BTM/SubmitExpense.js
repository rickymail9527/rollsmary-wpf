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

  handleChange = value => {
    const { onChange } = this.props;
    if (onChange) {
      onChange(value.target.name, value.target.value);
    }
  };

  render() {
    if(this.props.style === "BTM"){

    }
    return (
      <div className="BTM h-100">
        <Form className="mx-2 h-100 Container" onSubmit={this.handleSubmit}>
          <div className="d-flex flex-column justify-content-center h-100">
            <p className="Content-string" >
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
              placeholder="請輸入"
              className="input center"
              style={{
                border: "1px solid rgb(193,184,164)",
                lineHeight: "15vw"
              }}
              value={this.props.ivrpwd}
              onChange={this.handleChange}
              autoComplete="off"
            />

            {this.props.style === "BTM" && <Button
              color="primary"
              className="margin-confirm-button"
              size="lg"
              block
              style={{ letterSpacing: "15px" }}
            >
              確定
            </Button>}

            {this.props.style === "BTM" && <Button
              color="primary"
              className="margin-confirm-button"
              size="lg"
              block
              style={{ letterSpacing: "15px" }}
            >
              取消
            </Button>}

            {this.props.style === "SunFinancial" && 
              <input type="image" src={buttonImg} style={{ width: "100%" }} />       
            }

            {this.props.style === "SunFinancial" && 
              <input type="image" src={buttonImg} style={{ width: "100%" }} />       
            }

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
  onSubmit: PropTypes.func.isRequired //to inform redux to perform call api action to submit request
};
export default SubmitExpense;
