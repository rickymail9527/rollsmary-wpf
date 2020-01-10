using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentCommentViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentCommentViewModel>(TypeKey);
        }

        #region private properties
        //private string __wAuthCName = "";
        //private string __wAgentCodeIn = "";
        //private string __wAuthAgentCodeIn = null;

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private AuthorizedModel __Authorized = null;
        private string __BarCommentType = string.Empty;
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        #endregion private properties
        public UcCRMBarAgentCommentViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));

        }

        #region commands
        private ICommand _PopPageCommand;
        public ICommand PopPageCommand {
            get {
                if (_PopPageCommand == null) {
                    _PopPageCommand = new RelayCommand<object>((param) => PopPage(param));
                }
                return _PopPageCommand;
            }
        }

        #endregion commands

        #region getters and setters
        private string __wAgentCodeIn;
        public string wAgentCodeIn {
            get { return __wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref __wAgentCodeIn, value);
            }
        }

        private string __wCommentType;
        public string wCommentType {
            get { return __wCommentType; }
            set {
                Set(() => wCommentType, ref __wCommentType, value);
            }
        }

        private string __wRecentCount;
        public string wRecentCount {
            get { return __wRecentCount; }
            set {
                Set(() => wRecentCount, ref __wRecentCount, value);
                UcSubHeaderShowRecentVM.wSubTitle2 = wRecentCount;
            }
        }

        private string __wPastCount;
        public string wPastCount {
            get { return __wPastCount; }
            set {
                Set(() => wPastCount, ref __wPastCount, value);
                UcSubHeaderShowPastVM.wSubTitle2 = wPastCount;
            }
        }

        private List<CommentItem> __RecentList;
        public List<CommentItem> RecentList {
            get { return __RecentList; }
            set {
                Set(() => RecentList, ref __RecentList, value);
            }
        }

        private List<CommentItem> __PastList;
        public List<CommentItem> PastList {
            get { return __PastList; }
            set {
                Set(() => PastList, ref __PastList, value);
            }
        }

        private string __wTitle;
        public string wTitle {
            get { return __wTitle; }
            set {
                Set(() => wTitle, ref __wTitle, value);
            }
        }



        private string __wTitleImage;
        public string wTitleImage {
            get { return __wTitleImage; }
            set {
                Set(() => wTitleImage, ref __wTitleImage, value);
            }
        }

        private string __wRecentTitle;
        public string wRecentTitle {
            get { return __wRecentTitle; }
            set {
                Set(() => wRecentTitle, ref __wRecentTitle, value);
                UcSubHeaderShowRecentVM.wSubTitle = wRecentTitle;
            }
        }

        private string __wPastTitle;
        public string wPastTitle {
            get { return __wPastTitle; }
            set {
                Set(() => wPastTitle, ref __wPastTitle, value);
                UcSubHeaderShowPastVM.wSubTitle = wPastTitle;
            }
        }

        private bool __IsShowTab = false;
        public bool IsShowTab { get { return __IsShowTab; } set { Set(() => IsShowTab, ref __IsShowTab, value); } }

        private bool __IsShowRecent = false;
        public bool IsShowRecent { get { return __IsShowRecent; } set { Set(() => IsShowRecent, ref __IsShowRecent, value); } }

        private bool __IsShowPast = false;
        public bool IsShowPast { get { return __IsShowPast; } set { Set(() => IsShowPast, ref __IsShowPast, value); } }

        private UcCRMBarSubHeaderViewModel __UcSubHeaderShowRecentVM;
        public UcCRMBarSubHeaderViewModel UcSubHeaderShowRecentVM {
            get {
                if (__UcSubHeaderShowRecentVM == null) {
                    __UcSubHeaderShowRecentVM = new UcCRMBarSubHeaderViewModel();
                    __UcSubHeaderShowRecentVM.wSubTitle = wRecentTitle;
                    __UcSubHeaderShowRecentVM.wSubTitle2 = "(0)";
                    __UcSubHeaderShowRecentVM.PropertyChanged += __UcSubHeaderShowRecentVM_PropertyChanged;
                }
                return __UcSubHeaderShowRecentVM;
            }
        }

        private UcCRMBarSubHeaderViewModel __UcSubHeaderShowPastVM;
        public UcCRMBarSubHeaderViewModel UcSubHeaderShowPastVM {
            get {
                if (__UcSubHeaderShowPastVM == null) {
                    __UcSubHeaderShowPastVM = new UcCRMBarSubHeaderViewModel();
                    __UcSubHeaderShowPastVM.wSubTitle = wPastTitle;
                    __UcSubHeaderShowPastVM.wSubTitle2 = "(0)";
                    __UcSubHeaderShowPastVM.PropertyChanged += __UcSubHeaderShowPastVM_PropertyChanged;
                }
                return __UcSubHeaderShowPastVM;
            }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "CRM_RIGHT_BAR";
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                default:
                    __Authorized = Authorized;
                    GalaSoft.MvvmLight.Messaging.Messenger.Default.Send<Model.Messages.AuthorizedMessage>(
                    new Model.Messages.AuthorizedMessage() { pAuthorized = __Authorized });
                    Show_Detail(pFunctionCd);
                    break;
            }
        }

        /// <summary>
        /// CRM Bar CRM曲尺預設資料保密，List有多個，只要填寫一次，所以要更新其他的Authorized
        /// </summary>
        /// <param name="pAuthorized"></param>
        public void UpdateAuthorized(AuthorizedModel pAuthorized) {
            __Authorized = pAuthorized;
        }
        #endregion public functions

        #region private functions
        private void Check_Detail(string DetailTitle) {
            switch (DetailTitle) {
                // 
                case "SHOWTAB":
                    AuthorizedModel _Authorized = __Authorized;
                    string _crmBarFunctionCd = (__BarCommentType == "R") ? "CRMBAR_COMMENTREQUEST" : "CRMBAR_COMMENTCOMPLAIN";
                    Check_ActionCodeProcess("VIEW", null, _crmBarFunctionCd, _Authorized);
                    break;
                default:
                    Show_Detail(DetailTitle);
                    break;
            }
        }

        private void Show_Detail(string DetailTitle) {


            switch (DetailTitle) {

                case "SHOWTAB":
                case "CRMBAR_COMMENTREQUEST":
                case "CRMBAR_COMMENTCOMPLAIN":
                    IsShowTab = !IsShowTab;
                    if (IsShowTab) {
                        GetAgentComment(wAgentCodeIn, wCommentType);
                    }
                    break;

                case "SHOWRECENT":
                    IsShowRecent = !IsShowRecent;

                    break;

                case "SHOWPAST":
                    IsShowPast = !IsShowPast;

                    break;

            }
        }


        public async void GetAgentComment(string pAgentCodeIn, string pCommentType) {
            __BarCommentType = pCommentType;
            string ImagePath = "/RollsMary.Share;Component/Resources/images/CRMBarImage/";
            wTitle = pCommentType == "R" ? Lang.txtCommentRequest : Lang.txtComplain;
            wTitleImage = pCommentType == "R" ? ImagePath + "icn-requirement.png" : ImagePath + "icn-complaints.png";
            wRecentTitle = Lang.txtRecent + wTitle;
            wPastTitle = Lang.txtPast + wTitle;

            if (wAgentCodeIn != pAgentCodeIn)
                wAgentCodeIn = pAgentCodeIn;
            if (wCommentType != pCommentType)
                wCommentType = pCommentType;
            if (IsShowTab) {
                //IsBusy = true;
                GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                    AgentCodeIn = pAgentCodeIn,
                    CommentType = pCommentType
                };
                try {
                    GetAgentCommentRp _rtn = await __repository.GetAgentCommentAsync(_rt);
                    if (_rtn.wData != null) {

                        RecentList = GetCommentItems(_rtn.wData.Where(x => x.wStatus.Equals("UNTREATED") || x.wStatus.Equals("OPEN") || x.wStatus.Equals("INPROGRESS") || x.wStatus.Equals("PROGRESS")).ToList());
                        wRecentCount = "(" + RecentList.Count().ToString() + ")";
                        PastList = GetCommentItems(_rtn.wData.Where(x => x.wStatus.Equals("RESOLVED") || x.wStatus.Equals("CANCEL") || x.wStatus.Equals("CLOSE")).ToList());
                        wPastCount = "(" + PastList.Count().ToString() + ")";
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                } finally {
                    //IsBusy = false;
                }
            }
        }

        public List<CommentItem> GetCommentItems(List<SUNCRM_GetAgentCommentResult> pLst) {
            List<CommentItem> rst = new List<CRMBar.CommentItem>();
            foreach (SUNCRM_GetAgentCommentResult item in pLst) {
                rst.Add(new CommentItem() {
                    RowID = item.RowID,
                    wRefNo = item.wRefNo,
                    wType = item.wType,
                    wSubject = item.wSubject != string.Empty ? item.wSubject + " | " : string.Empty,
                    wContent = item.wContent,
                    wUpdDt = Lang.txtLastUpdate + " : " + item.wUpdDt.ToString(ConstantString.STR_DATEMINUTE),
                    wComplaintStatus = CommentStatusLst.Options.Where(x => x.Key.Equals(item.wStatus)).Select(x => x.Title).FirstOrDefault(),
                    wStatusColor = CommentStatusLst.Options.Where(x => x.Key.Equals(item.wStatus)).Select(x => x.wDescr).FirstOrDefault(),
                    wUpdCName = Lang.global_txtActionCode + " : " + item.wUpdCName
                });
            }
            return rst;

        }

        void __UcSubHeaderShowRecentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsShowSub":
                    Check_Detail("SHOWRECENT");
                    break;
            }
        }

        void __UcSubHeaderShowPastVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsShowSub":
                    Check_Detail("SHOWPAST");
                    break;
            }
        }

        private void PopPage(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();
            string _pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
            object _pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;
            CommentItem _rec = _pRecord as CommentItem;
            switch (_pPage) {
                case "ViewComplainDtl":
                    if (_rec.wType == "C") {
                        ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CORPEVENTLST, bRowID = _rec.RowID ?? 0 };
                        CreatePopup("CRM.Other.dll", "CRM.Other.View.ComplaintDtlView", this.FunctionCd, _param, true, ActionType.UPDATE);

                    } else {
                        ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ADVICELST, bRowID = _rec.RowID ?? 0 };
                        CreatePopup("CRM.Other.dll", "CRM.Other.View.AdviceDtlView", this.FunctionCd, _param, true, ActionType.UPDATE);
                    }

                    break;



            }
        }
        #endregion private functions
    }

    public class CommentItem {

        public string wSubject { get; set; }
        public string wContent { get; set; }
        public string wUpdDt { get; set; }
        public string wComplaintStatus { get; set; }
        public string wStatusColor { get; set; }
        public string wUpdCName { get; set; }
        public string wRefNo { get; set; }
        public long? RowID { get; set; }
        public string wType { get; set; }

    }
}
