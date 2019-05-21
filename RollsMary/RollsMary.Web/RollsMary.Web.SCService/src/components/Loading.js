import React from "react";
import { ClipLoader } from "halogenium";
export default function Loading(props) {
  return (
    <div
      style={{
        height: "100vh",
        width: "100%",
        display: "flex",
        alignItems: "center",
        justifyContent: "center",
        position: "fixed",
        top: 0,
        left:0,
        zIndex: "9999",
        backgroundColor: "rgba(0, 0, 0, 0.6)"
      }}
    >
      <ClipLoader color="#637203" size="50vw" margin="4px" />
    </div>
  );
}
