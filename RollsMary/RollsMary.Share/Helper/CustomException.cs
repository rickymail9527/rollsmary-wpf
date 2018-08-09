using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Share.Helper {

    public class CustomException : Exception {
        public DialogType dialogType { get; set; }

        public CustomException(string pMsg)
            : base(pMsg) {
            dialogType = DialogType.Information;
        }

        public CustomException(DialogType pDialogType, string pMsg)
            : base(pMsg) {
            dialogType = pDialogType;
        }
    }
}