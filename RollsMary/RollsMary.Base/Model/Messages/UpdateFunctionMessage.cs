using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class UpdateFunctionMessage : MessageBase {
        public string pFunctionCd { get; set; }
    }
}