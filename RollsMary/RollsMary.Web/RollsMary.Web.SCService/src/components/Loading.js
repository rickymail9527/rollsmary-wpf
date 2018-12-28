import React from "react";
import { ClipLoader } from "halogenium";
export default function Loading() {
    return (
      <div
        style={{
          height: "100vh",
          display: "flex",
          alignItems: "center",
          justifyContent: "center"
        }}
      >
        <ClipLoader color="#637203" size="50vw" margin="4px" />
      </div>
    );
  }