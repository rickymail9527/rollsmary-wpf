using GalaSoft.MvvmLight.Messaging;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;

namespace RollsMary.Base.Model {

    public class PopupReturnMessage : MessageBase {
        public string pFunctionCd { get; set; }

        public PopupResultType pResult { get; set; }

        public ModelBase pResultModel { get; set; }
    }
}