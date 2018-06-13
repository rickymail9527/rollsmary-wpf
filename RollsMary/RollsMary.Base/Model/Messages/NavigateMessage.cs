using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class NavigateMessage : MessageBase {
        public string Namespace { get; set; }

        public string LibraryName { get; set; }

        public string MenuFunctionCd { get; set; }
    }
}