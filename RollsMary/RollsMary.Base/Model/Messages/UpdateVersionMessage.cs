using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class UpdateVersionMessage : MessageBase {
        public string Version { get; set; }
        public char ForceUpdate { get; set; }
    }
}