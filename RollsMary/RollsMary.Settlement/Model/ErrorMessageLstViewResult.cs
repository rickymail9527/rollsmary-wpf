using System.Runtime.Serialization;
using System;
using System.ComponentModel;
using System.Windows;

namespace RollsMary.Settlement.Model {
    public class ErrorMessageLstViewResult {
        public string wAgentCode { get; set; }
        public string wChipCode { get; set; }
        public string wErrMsg { get; set; }
    }
}
