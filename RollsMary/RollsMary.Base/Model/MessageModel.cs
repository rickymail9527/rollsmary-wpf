
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;

namespace RollsMary.Base.Model {

    /// <summary>
    /// Lst for every page for on / off checking
    /// </summary>
    public class MessageModel : ModelBase {
        public DialogType dialogType { get; set; }

        public string pMessage { get; set; }

        public string pActionType {get;set;}

        public string pFunctionCode { get; set; }
    
        
    }
}