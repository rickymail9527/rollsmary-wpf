import React from "react";

export default function PaymentProcess(props) {
  const { style } = props;
  let FontStyle = style === "BTM" ? "" : "fontWhite";
  return (
    <div className={`${style}Bg h-100`}>
        <span className={`${FontStyle} SubmitProcessString centered`}>
          交易進行中，請稍候 <br />
          請勿退出此頁面
        </span>
    </div>
  );
}
