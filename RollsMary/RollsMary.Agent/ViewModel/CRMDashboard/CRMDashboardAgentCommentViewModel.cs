using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Base.ViewModel.UserControls.CRM;
using RollsMary.Share.Global;
using RollsMary.Share.Global.OptionLst.CRM;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentCommentViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {

        public override void Cleanup() {
            if (_UcCompAllStatusVM != null) {
                _UcCompAllStatusVM.Cleanup();
            }
            if (_UcDateVM != null) {
                _UcDateVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentCommentViewModel>(TypeKey);
        }

        public CRMDashboardAgentCommentViewModel(Service.IAgentRepository rp) {
            __repository = rp;
            SearchCommand = new RelayCommand(onSearchCommand);
        }

        #region getter and setter 

        private Service.IAgentRepository __repository;
        private ObservableCollection<GetAgentCommentResult> __AgentCommentDtl = new ObservableCollection<GetAgentCommentResult>();
        public ObservableCollection<GetAgentCommentResult> AgentCommentDtl { get { return __AgentCommentDtl; } set { Set(() => AgentCommentDtl, ref __AgentCommentDtl, value); } }
        private List<GetAgentCommentResult> OriginalList = new List<GetAgentCommentResult>();

        public string wAgentCodeIn { get; set; }

        private UcCompanyViewModel _UcCompAllStatusVM;

        public UcCompanyViewModel UcCompAllStatusVM {
            get {
                if (_UcCompAllStatusVM == null) {
                    _UcCompAllStatusVM = new UcCompanyViewModel();
                    _UcCompAllStatusVM.IsShowCurrCode = false;
                    _UcCompAllStatusVM.IsShowComp = false;
                    _UcCompAllStatusVM.wLocationText = Lang.txtArea;
                    _UcCompAllStatusVM.wCompNo = 0;
                    _UcCompAllStatusVM.wCageCodeIn = "";
                }
                return _UcCompAllStatusVM;
            }
        }

        private UcDateRangeViewModel _UcDateVM;

        public UcDateRangeViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateRangeViewModel();
                    _UcDateVM.IsShowTimePeriod = true;
                    _UcDateVM.IsShowDateRange = true;
                }
                return _UcDateVM;
            }
        }

        //private ObservableCollection<Option> _CommentType;
        public List<Option> CommentType {
            get {
                //if (_CommentType == null) {
                //    _CommentType = new ObservableCollection<Option>();
                //    _CommentType.Add(new Option() { Key = "A", Title = "全部" });
                //    _CommentType.Add(new Option() { Key = "R", Title = "意見/需求" });
                //    _CommentType.Add(new Option() { Key = "C", Title = "投訴" });
                //}
                //return _CommentType;
                return CRMCommentTypeLst.OptionsAll;
            }
        }



        private string _SelectedType;
        public string SelectedType {
            get { return _SelectedType; }
            set {
                Set(() => SelectedType, ref _SelectedType, value);
                if (OriginalList != null) {
                    AgentCommentDtl = new ObservableCollection<GetAgentCommentResult>(_SelectedType == "A" ? OriginalList : OriginalList.Where(x => x.wType == _SelectedType));
                }
            }
        }

        #endregion


        #region Command
        public RelayCommand SearchCommand { get; private set; }

        #endregion Command

        #region Private Function

        private void onSearchCommand() {
            if (UcDateVM.wFmDate.HasValue && UcDateVM.wToDate.HasValue) {
                IsBusy = true;
                OriginalList.Clear();
                AgentCommentDtl.Clear();
                var rp = __repository.GetAgentComment(new AgentService.GetAgentCommentRt() {
                    pAgentCodeIn = wAgentCodeIn,
                    pType = string.IsNullOrEmpty(SelectedType) ? "A" : SelectedType,
                    pLangCode = LoginInfo.wUsrSysLang,
                    pDateFrom = UcDateVM.wFmDate.Value,
                    pDateTo = UcDateVM.wToDate.Value,
                    pCompNo = UcCompAllStatusVM.wCompNo,
                    pLocation = UcCompAllStatusVM.wLocation
                });
                if (rp.wRecordCount > 0) {
                    OriginalList = rp.wLst.ToList();
                    AgentCommentDtl = new ObservableCollection<GetAgentCommentResult>(OriginalList);
                } else {
                    ShowMessage(Share.Global.Constants.DialogType.Information, Lang.global_msgNoRecord);
                }
                IsBusy = false;
            } else {
                ShowMessage(Share.Global.Constants.DialogType.Caution, Lang.msgRptNeedDate);
            }
        }

        #endregion  Private Function
    }
}
