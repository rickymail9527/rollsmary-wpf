using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class IVRActionVerifyRequestMessage : MessageBase {
        public string wGuid { get; set; }

        public string wStatus { get; set; }
    }
}