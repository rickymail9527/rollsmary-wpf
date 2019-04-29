using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.ComponentModel;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Base.Model {

    public class PopupBindingMessage : MessageBase {
        public BaseCore pView { get; set; }

        public Window pWindow { get; set; }

        public FlowModel pFlowParam { get; set; }

        public ModelBase pParam { get; set; }

        public AuthorizedModel pAuthorized { get; set; }

        public ActionType pActionType { get; set; }

        public string pTypeKey { get; set; }

        [DefaultValue(false)]
        public bool IsPopupButton { get; set; }

        [DefaultValue(false)]
        public bool IsFullScreen { get; set; }

        public string pTitleBarText { get; set; } = "";

        private ScrollBarVisibility __pScrollBarVisibility = ScrollBarVisibility.Auto;
        //[DefaultValue(ScrollBarVisibility.Auto)]
        public ScrollBarVisibility pScrollBarVisibility {
            get {
                return __pScrollBarVisibility;
            }
            set {
                __pScrollBarVisibility = value;
            }
        }
    }
}