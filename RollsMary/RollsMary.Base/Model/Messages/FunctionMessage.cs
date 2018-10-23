using GalaSoft.MvvmLight.Messaging;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.ComponentModel;
using System.Windows.Controls;

namespace RollsMary.Base.Model {

    public class FunctionMessage : MessageBase {

        /// <summary>
        /// Function code corresponding to that menu item
        /// </summary>
        public string pMenuFunctionCd { get; set; }

        //public string pTypeKey { get; set; }

        /// <summary>
        /// Unique key of one specific object type
        /// </summary>
        [DefaultValue("")]
        public string pParentTypeKey { get; set; }

        /// <summary>
        /// Class namespace of that type, including the class name
        /// </summary>
        public string pNamespace { get; set; }

        /// <summary>
        /// Assembly name of that type
        /// </summary>
        public string pLibraryName { get; set; }

        //Call from function
        public Type pViewType { get; set; }

        //Token if you need a return msg when popup
        public string pRtnToken { get; set; }

        //Param for Flow
        public FlowModel pFlowParam { get; set; }

        //Param for function call function
        public ModelBase pParam { get; set; }

        //Authorized when call popup, once time only
        public AuthorizedModel pAuthorized { get; set; }

        public object pPassBackKey { get; set; }

        public ActionType pActionType { get; set; }

        [DefaultValue(false)]
        public CallMethod pCallMethod { get; set; }

        [DefaultValue(false)]
        public bool IsPopupButton { get; set; }

        [DefaultValue(true)]
        public bool IsPopupAutoLocation { get; set; }

        /// <summary>
        /// 用于Fix  Popup 可以跟番果 main page location (dual mon), e.g.查數易. 
        /// false即 SizeToContent="WidthAndHeight",  true即SizeToContent="Width",Height="700"
        /// 如果用PopupBaseWindowView_Manual，則不會跟location,所以改用PopupBaseWindowView，但又太高，所以加上此Field
        /// </summary>
        [DefaultValue(false)]
        public bool IsFixedHeight { get; set; }

        [DefaultValue(false)]
        public bool IsPopupFullScreen { get; set; }

        public bool IsPopupCustomTitleBar { get; set; } = false;

        public string pTitleBarText { get; set; } = "";

        public PopupReturnMessage pReturnMsg { get; set; }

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

    public enum CallMethod {
        Page,
        Popup,
        FlowPopup
    }
}