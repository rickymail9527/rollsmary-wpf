using GalaSoft.MvvmLight.Messaging;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Base.Model.Messages {
   public class AuthorizedMessage : MessageBase {
        public AuthorizedModel pAuthorized { get; set; }
    }
}
