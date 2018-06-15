using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class TypeKeyTaskMessage : MessageBase {
        public string pTypeKey { get; set; }

        public string pTaskKey { get; set; }
    }
}