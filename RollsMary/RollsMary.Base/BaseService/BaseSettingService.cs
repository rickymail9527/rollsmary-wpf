using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using System;
using System.Threading;
using System.Windows;
using System.Windows.Media;

namespace RollsMary.Base.ViewModel {

    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {
        public Window ParentWindow = null;

        /// <summary>
        /// For load CheckLst Model
        /// Format
        /// "wFunctionCd,wFunctionCd"
        /// 
        /// Special handle "ALLPASS_INCODE" for more than one function code in one page. when set view model
        /// </summary>
        public string FunctionCd = "";
        public string SearchStr_Org = "FirstSearch";   //For UcPager Check Search value 
        public string SearchStr = "";   //For Keep User eUserEnquiryLog
        public string TransferGuid = ""; //Client Guid for Check duplicate Transaction

        private string __moduleType;
        public string ModuleTitle {
            get { return __moduleType; }
            set {
                if (__moduleType != value) {
                    __moduleType = value;
                    Messenger.Default.Send<PopupUpdateTitleMessage>(new PopupUpdateTitleMessage() { pPageTitle = __moduleType });
                }
            }

        }
        public string MenuFunctionCd = "";
        public string LibraryName = "";
        public string ClassNamespace = "";

        private string __typeKey = "";


        public string ParentTypeKey = "";

        public ImageSource ImageSourceExt1 = null;
        public ImageSource ImageSourceExt2 = null;
        public ImageSource ImageSourceExt3 = null;
        public ImageSource ImageSourceExt4 = null;
        public ImageSource ImageSourceExt5 = null;

        public string LabelExt1 = "";
        public string LabelExt2 = "";
        public string LabelExt3 = "";
        public string LabelExt4 = "";
        public string LabelExt5 = "";

        public string Ext1ActionType = "";
        public string Ext2ActionType = "";
        public string Ext3ActionType = "";
        public string Ext4ActionType = "";
        public string Ext5ActionType = "";

        #region getter and setter
        public string TypeKey {
            get { return __typeKey; }
            set { Set(() => TypeKey, ref __typeKey, value); }
        }

        private DateTime __lastActiveTime = DateTime.Now;
        public DateTime LastActiveTime {
            get { return __lastActiveTime; }
            set { Set(() => LastActiveTime, ref __lastActiveTime, value); }
        }

        //can user delete the records
        private bool canDelete;
        public bool CanDelete {
            get { return canDelete; }
            set { this.Set(() => CanDelete, ref canDelete, value); }
        }
        #endregion getter and setter

        /// <summary>
        /// Please Set Default value here
        /// <para> 1. FunctionLst </para>
        /// <para>Format : "wFunctionCd,wFunctionCd"</para>
        /// <para>　</para>
        /// <para>2. ModuleTitle </para>
        /// <para>　</para>
        /// <para>3.Ext1ActionType (if in use) </para>
        /// <para>3.Ext2ActionType (if in use) </para>
        /// <para>3.Ext3ActionType (if in use) </para>
        /// <para>3.Ext4ActionType (if in use) </para>
        /// <para>3.Ext5ActionType (if in use) </para>
        ///
        /// <para>4.LabelExt1 (if in use) </para>
        /// <para>4.LabelExt2 (if in use) </para>
        /// <para>4.LabelExt3 (if in use) </para>
        /// <para>4.LabelExt4 (if in use) </para>
        /// <para>4.LabelExt5 (if in use) </para>
        /// </summary>
        public virtual void Set_ViewModel() {
            //// Move code below from ViewModelBase.cs in order to used in dynamic view like 'IOUPenaltyAdjLstViewModel'
            Set_CommandEnable();
            Set_CommandVisibilty();
            Thread.CurrentThread.CurrentCulture = (System.Globalization.CultureInfo)Thread.CurrentThread.CurrentCulture.Clone();
            //Thread.CurrentThread.CurrentCulture.DateTimeFormat.ShortDatePattern = RollsMary.Share.Global.Constants.ConstantString.STR_DATE;
            Thread.CurrentThread.CurrentCulture.DateTimeFormat.ShortTimePattern = RollsMary.Share.Global.Constants.ConstantString.STR_DATE_HOURMIN;
            this.CanDelete = this.Check_RoleFunction("DELETE", this.FunctionCd);
        }


    }
}