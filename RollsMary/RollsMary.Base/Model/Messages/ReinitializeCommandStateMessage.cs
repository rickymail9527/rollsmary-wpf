using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class ReinitializeCommandStateMessage : MessageBase {
       public string pTypeKey { get; set; }
    }
}