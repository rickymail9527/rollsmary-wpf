using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;
namespace RollsMary.Poker.ViewModel {

    public class PokerNewsDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            if (__PokerNewsDTVM != null)
                __PokerNewsDTVM.Cleanup();


            if (__PokerNewsEffectDTVM != null)
                __PokerNewsEffectDTVM.Cleanup();


            if (__PokerNewsExpireDTVM != null)
                __PokerNewsExpireDTVM.Cleanup();

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerNewsLstViewModel>(TypeKey);

        }

        private IPokerRepository _repository;

        public PokerNewsDtlViewModel(IPokerRepository pRepository) { _repository = pRepository; }

        public override void Set_ViewModel() {


            FunctionCd = ViewModelCode.POKERNEWSDTL;
            SetDtlTitleName(Lang.typePOKERDTL_Core);
            ModuleTitle = Lang.typePOKERDTL_Core;
            this.TitleName = Lang.typePOKERDTL_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {

            if (ParamIn != null) {
                Set_CommandEnable(CommandLst.AddCommand, false, false);
                switch (ParamIn.bActionType) {
                    case ActionType.EDIT:
                        wTitleName = Lang.txtEditPokerNews;
                        PokerNewsData = ParamIn.bData as GetPokerNewsResult;
                        if (PokerNewsData != null) {
                            wRecstatus = PokerNewsData.RecStatus.ToString() == "A" ? true : false;
                            wIsPinTop = PokerNewsData.IsPinTop.ToString() == "Y" ? true : false;
                            wGameType = PokerNewsData.GameType;
                            wPrivacyView = PokerNewsData.PrivacyView;
                            PokerTranRID = PokerNewsData.PokerTranRID;
                            PokerNewsDTVM.wDate = PokerNewsData.NewsDT;
                            PokerNewsDTVM.wTime = PokerNewsData.NewsDT;
                            PokerNewsEffectDTVM.wDate = PokerNewsData.EffectDT;
                            PokerNewsEffectDTVM.wTime = PokerNewsData.EffectDT;
                            PokerNewsExpireDTVM.wDate = PokerNewsData.ExpireDT;
                            PokerNewsExpireDTVM.wTime = PokerNewsData.ExpireDT;
                        }
                        LoadData();
                        LoadPokerTranLst();
                        IsNew = false;
                        break;
                    case ActionType.INSERT:
                        wTitleName = Lang.txtNewPokerNews;
                        IsNew = true;
                        PokerNewsDTVM.wIsEnabled = true;
                        PokerNewsEffectDTVM.wIsEnabled = true;
                        PokerNewsExpireDTVM.wIsEnabled = true;
                        PokerNewsDTVM.wDate = DateTime.UtcNow.AddHours(8);
                        PokerNewsDTVM.wTime = DateTime.UtcNow.AddHours(8);
                        PokerNewsEffectDTVM.wDate = DateTime.UtcNow.AddHours(8);
                        PokerNewsEffectDTVM.wTime = DateTime.UtcNow.AddHours(8);
                        PokerNewsExpireDTVM.wDate = DateTime.UtcNow.AddHours(8);
                        PokerNewsExpireDTVM.wTime = DateTime.UtcNow.AddHours(8);
                        LoadPokerTranLst();
                        break;
                }
                //  Run_Base_Command(CommandLst.SearchCommand);
                base.Preload();
            }
        }


        #region private
        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadData();
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private GetPokerNewsResult __PokerNewsData = new GetPokerNewsResult();
        public GetPokerNewsResult PokerNewsData {
            get { return __PokerNewsData; }
            set {
                Set(() => PokerNewsData, ref __PokerNewsData, value);
            }
        }


        private DataList<GetPokerNewsGroupResult> __PokerNewsGroupLst = new DataList<GetPokerNewsGroupResult>();
        public DataList<GetPokerNewsGroupResult> PokerNewsGroupLst {
            get { return __PokerNewsGroupLst; }
            set {
                Set(() => PokerNewsGroupLst, ref __PokerNewsGroupLst, value);
            }
        }

        private DataList<GetPokerNewsGroupResult> __tempPokerNewsGroupLst = new DataList<GetPokerNewsGroupResult>();
        public DataList<GetPokerNewsGroupResult> tempPokerNewsGroupLst {
            get { return __tempPokerNewsGroupLst; }
            set {
                Set(() => tempPokerNewsGroupLst, ref __tempPokerNewsGroupLst, value);
            }
        }

        private DataList<GetPokerNewsContentResult> __PokerNewsContentLst = new DataList<GetPokerNewsContentResult>();
        public DataList<GetPokerNewsContentResult> PokerNewsContentLst {
            get { return __PokerNewsContentLst; }
            set {
                Set(() => PokerNewsContentLst, ref __PokerNewsContentLst, value);
            }
        }


        private GetPokerNewsContentResult __PokerNewsContentData = new GetPokerNewsContentResult();
        public GetPokerNewsContentResult PokerNewsContentData {
            get { return __PokerNewsContentData; }
            set {
                Set(() => PokerNewsContentData, ref __PokerNewsContentData, value);
            }
        }


        private DataList<GetPokerTranLstResult> _PokerTranLst = new DataList<GetPokerTranLstResult>();
        public DataList<GetPokerTranLstResult> PokerTranLst {
            get { return _PokerTranLst; }
            set {
                Set(() => PokerTranLst, ref _PokerTranLst, value);
            }
        }

        private bool _wRecstatus = false;
        public bool wRecstatus {

            get { return _wRecstatus; }
            set {
                Set(() => wRecstatus, ref _wRecstatus, value);
            }
        }

        private bool _wIsPinTop = false;
        public bool wIsPinTop {

            get { return _wIsPinTop; }
            set {
                Set(() => wIsPinTop, ref _wIsPinTop, value);
            }
        }




        private string _wGameType = "N";
        public string wGameType {

            get { return _wGameType; }
            set {
                Set(() => wGameType, ref _wGameType, value);
                if (wGameType == "open_area" || wGameType == "public") {
                    VisPokerTran = Visibility.Visible;
                } else {
                    VisPokerTran = Visibility.Collapsed;
                    PokerTranRID = 0;
                }
            }
        }

        private string _wPrivacyView = "N";
        public string wPrivacyView {

            get { return _wPrivacyView; }
            set {
                Set(() => wPrivacyView, ref _wPrivacyView, value);
            }
        }

        private string _wTitleName = string.Empty;
        public string wTitleName {

            get { return _wTitleName; }
            set {
                Set(() => wTitleName, ref _wTitleName, value);
            }
        }


        private bool _wIsCheckedHome = false;
        public bool wIsCheckedHome {

            get { return _wIsCheckedHome; }
            set {
                Set(() => wIsCheckedHome, ref _wIsCheckedHome, value);
                if (!wIsCheckedHome) {
                    if (PokerNewsGroupLst.Where(q => q.Group == "HOME").Any()) {
                        tempPokerNewsGroupLst.Add(new GetPokerNewsGroupResult { PokerNewsRID = ParamIn.bActionType == ActionType.INSERT ? 0 : PokerNewsData.RowID, Group = "HOME", RecordState = "D" });
                    }
                } else {
                    if (!PokerNewsGroupLst.Where(q => q.Group == "HOME").Any()) {
                        tempPokerNewsGroupLst.Add(new GetPokerNewsGroupResult { PokerNewsRID = ParamIn.bActionType == ActionType.INSERT ? 0 : PokerNewsData.RowID, Group = "HOME", RecordState = "I" });
                    }
                }
            }
        }


        private bool _wIsCheckAppointMent = false;
        public bool wIsCheckAppointMent {

            get { return _wIsCheckAppointMent; }
            set {
                Set(() => wIsCheckAppointMent, ref _wIsCheckAppointMent, value);
                if (!wIsCheckAppointMent) {
                    if (PokerNewsGroupLst.Where(q => q.Group == "APPOINTMENT").Any()) {
                        tempPokerNewsGroupLst.Add(new GetPokerNewsGroupResult { PokerNewsRID = ParamIn.bActionType == ActionType.INSERT ? 0 : PokerNewsData.RowID, Group = "HOME", RecordState = "D" });
                    }
                } else {
                    if (!PokerNewsGroupLst.Where(q => q.Group == "APPOINTMENT").Any()) {
                        tempPokerNewsGroupLst.Add(new GetPokerNewsGroupResult { PokerNewsRID = ParamIn.bActionType == ActionType.INSERT ? 0 : PokerNewsData.RowID, Group = "HOME", RecordState = "I" });
                    }
                }
            }
        }

        private bool _IsNew = false;
        public bool IsNew {

            get { return _IsNew; }
            set {
                Set(() => IsNew, ref _IsNew, value);
            }
        }

        private long? __PokerTranRID = 0;
        public long? PokerTranRID {
            get {
                return __PokerTranRID;
            }
            set {
                Set(() => PokerTranRID, ref __PokerTranRID, value);
            }
        }

        private DataList<Option> __GameLst = new DataList<Option>();
        public DataList<Option> GameLst {
            get {
                return __GameLst;
            }
            set { Set(() => GameLst, ref __GameLst, value); }
        }

        private Visibility _VisPokerTran = Visibility.Collapsed;
        public Visibility VisPokerTran {
            get { return _VisPokerTran; }
            set { Set(() => VisPokerTran, ref _VisPokerTran, value); }
        }


        #endregion


        #region uc
        private UcDateViewModel __PokerNewsDTVM = null;

        public UcDateViewModel PokerNewsDTVM {
            get {
                if (__PokerNewsDTVM == null) {
                    __PokerNewsDTVM = new UcDateViewModel();
                    __PokerNewsDTVM.IsShowDate = true;
                    __PokerNewsDTVM.IsShowTime = true;
                    __PokerNewsDTVM.IsShowYear = false;
                    __PokerNewsDTVM.IsShowYearMth = false;
                    __PokerNewsDTVM.IsShowDateText = false;
                    __PokerNewsDTVM.wDate = DateTime.UtcNow.AddHours(8);
                    __PokerNewsDTVM.wTime = DateTime.UtcNow.AddHours(8);
                    __PokerNewsDTVM.wIsEnabled = false;
                }

                return __PokerNewsDTVM;
            }
        }


        private UcDateViewModel __PokerNewsEffectDTVM = null;

        public UcDateViewModel PokerNewsEffectDTVM {
            get {
                if (__PokerNewsEffectDTVM == null) {
                    __PokerNewsEffectDTVM = new UcDateViewModel();
                    __PokerNewsEffectDTVM.IsShowDate = true;
                    __PokerNewsEffectDTVM.IsShowTime = true;
                    __PokerNewsEffectDTVM.IsShowYear = false;
                    __PokerNewsEffectDTVM.IsShowYearMth = false;
                    __PokerNewsEffectDTVM.IsShowDateText = false;
                    __PokerNewsEffectDTVM.wDate = DateTime.UtcNow.AddHours(8);
                    __PokerNewsEffectDTVM.wTime = DateTime.UtcNow.AddHours(8);
                    __PokerNewsEffectDTVM.wIsEnabled = false;
                }

                return __PokerNewsEffectDTVM;
            }
        }


        private UcDateViewModel __PokerNewsExpireDTVM = null;

        public UcDateViewModel PokerNewsExpireDTVM {
            get {
                if (__PokerNewsExpireDTVM == null) {
                    __PokerNewsExpireDTVM = new UcDateViewModel();
                    __PokerNewsExpireDTVM.IsShowDate = true;
                    __PokerNewsExpireDTVM.IsShowTime = true;
                    __PokerNewsExpireDTVM.IsShowYear = false;
                    __PokerNewsExpireDTVM.IsShowYearMth = false;
                    __PokerNewsExpireDTVM.IsShowDateText = false;
                    __PokerNewsExpireDTVM.wDate = DateTime.UtcNow.AddHours(8);
                    __PokerNewsExpireDTVM.wTime = DateTime.UtcNow.AddHours(8);
                    __PokerNewsExpireDTVM.wIsEnabled = false;
                }

                return __PokerNewsExpireDTVM;
            }
        }

        #endregion


        #region Command

        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private ICommand _AddNewPokerNewsContentCommand;
        public ICommand AddNewPokerNewsContentCommand {
            get {
                if (_AddNewPokerNewsContentCommand == null) {
                    _AddNewPokerNewsContentCommand = new RelayCommand<object>((param) => AddNewPokerNewsContent());
                }
                return _AddNewPokerNewsContentCommand;
            }
        }

        private void EditData(object pRecord) {
            GetPokerNewsContentResult GetPokerNewsContentData = pRecord as GetPokerNewsContentResult;
            ModelBase _param = new ModelBase() { bData = GetPokerNewsContentData, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.POKERNEWSCONTENTDTL };
            CreatePopup(typeof(View.Popup.PopupPokerNewsContentDtlView), ViewModelCode.POKERNEWSCONTENTDTL, _param, true);
        }

        private void AddNewPokerNewsContent() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.POKERNEWSCONTENTDTL, bRowID = PokerNewsData.RowID };
            CreatePopup(typeof(View.Popup.PopupPokerNewsContentDtlView), ViewModelCode.POKERNEWSCONTENTDTL, _param, true);
        }

        public override void Run_AddCommand() {

            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_SaveCommand() {

            SaveData(ParamIn.bActionType);
            base.Run_SaveCommand();
        }

        private async void LoadData() {
            IsBusy = true;
            try {
                var _Task_GetPokerNewsGroup = Task.Run(() => _repository.GetPokerNewsGroupAsync(new GetPokerNewsGroupRt { pPokerNewsRID = PokerNewsData.RowID }));
                var _Task_GetPokerNewsContent = Task.Run(() => _repository.GetPokerNewsContentAsync(new GetPokerNewsContentRt { pPokerNewsRID = PokerNewsData.RowID }));

                await Task.WhenAll(_Task_GetPokerNewsGroup, _Task_GetPokerNewsContent);


                if (_Task_GetPokerNewsGroup.Result.wLst != null) {
                    PokerNewsGroupLst = new DataList<GetPokerNewsGroupResult>(_Task_GetPokerNewsGroup.Result.wLst);
                    if (_Task_GetPokerNewsGroup.Result.wLst.Where(q => q.Group == "HOME").Any()) {
                        wIsCheckedHome = true;
                    }
                    if (_Task_GetPokerNewsGroup.Result.wLst.Where(q => q.Group == "APPOINTMENT").Any()) {
                        wIsCheckAppointMent = true;
                    }
                }


                if (_Task_GetPokerNewsContent.Result.wLst != null) {

                    PokerNewsContentLst = new DataList<GetPokerNewsContentResult>(_Task_GetPokerNewsContent.Result.wLst);
                } else {

                    PokerNewsContentLst = new DataList<GetPokerNewsContentResult>();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + ex.Message);

            } finally {
                IsBusy = false;
            }

        }


        private async void SaveData(ActionType pActionType) {

            try {
                string _RecordState = "N";
                if (pActionType == ActionType.INSERT)
                    _RecordState = "I";
                else if (pActionType == ActionType.EDIT)
                    _RecordState = "U";
                else if (pActionType == ActionType.DELETE)
                    _RecordState = "D";

                List<GetPokerNewsResult> _PokerNewsLst = new List<GetPokerNewsResult>();
                List<GetPokerNewsContentResult> _PokerNewsContentLst = new List<GetPokerNewsContentResult>();
                List<GetPokerNewsGroupResult> _PokerNewsGroupLst = new List<GetPokerNewsGroupResult>();

                //PokerNews
                GetPokerNewsResult _PokerNewsRt = new GetPokerNewsResult() {
                    RowID = pActionType == ActionType.INSERT ? 0 : PokerNewsData.RowID,
                    PokerTranRID = PokerTranRID ?? 0,
                    EffectDT = pActionType == ActionType.INSERT ? DateTime.UtcNow.AddHours(8) : PokerNewsData.EffectDT,
                    ExpireDT = pActionType == ActionType.INSERT ? DateTime.UtcNow.AddHours(8) : PokerNewsData.ExpireDT,
                    PrivacyView = wPrivacyView,
                    PrivacyViewData = "",
                    NewsDT = pActionType == ActionType.INSERT ? DateTime.UtcNow.AddHours(8) : PokerNewsData.NewsDT,
                    IsPinTop = Convert.ToChar(wIsPinTop ? "Y" : "N"),
                    RecStatus = Convert.ToChar("A"),
                    UpdBy = base.UpdateAuthRid ?? 0,
                    UpdDT = DateTime.UtcNow.AddHours(8),
                    CrtBy = pActionType == ActionType.INSERT ? base.UpdateAuthRid ?? 0 : PokerNewsData.CrtBy,
                    CrtTimestamp = pActionType == ActionType.INSERT ? DateTime.UtcNow.AddHours(8) : PokerNewsData.CrtTimestamp,
                    RecordState = _RecordState
                };

                _PokerNewsLst.Add(_PokerNewsRt);

                if (tempPokerNewsGroupLst.Count() > 0) {
                    foreach (GetPokerNewsGroupResult item in tempPokerNewsGroupLst) {
                        _PokerNewsGroupLst.Add(item);
                    }
                }

                SetProcessPokerNewsRt _rt = new SetProcessPokerNewsRt() {
                    pPokerNewsInfoData = _PokerNewsLst.ToArray(),
                    pPokerNewsContentInfoData = _PokerNewsContentLst.ToArray(),
                    pPokerNewsGroupInfoData = _PokerNewsGroupLst.ToArray(),
                    bMainCompNo = LoginInfo.wCompNo
                };

                SetProcessPokerNewsRp _rp = await _repository.SetProcessPokerNewsAsync(_rt);
                if (_rp != null) {
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        Run_CloseCommand(PopupResultType.Success);
                    } else {
                        ShowMessage(DialogType.Information, _rp.msg);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private async void LoadPokerTranLst() {
            try {
                GetPokerTranLstRt _rt = new GetPokerTranLstRt() {
                    pAgentCodeIn = "",
                    pTranAgentRecStatus = "",
                    pCompNo = 0,
                    pCurrCode = "",
                    pRecStage = "",
                    pTableCodeIn = ""
                };
                GetPokerTranLstRp _rp = await _repository.GetPokerTranLstAsync(_rt);
                PokerTranLst = new DataList<GetPokerTranLstResult>(_rp.wLst);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        DataList<Option> tmpGameLst = new DataList<Option>();
                        tmpGameLst.Add(new Option { KeyID = 0, Title = "" });
                        if (ParamIn.bActionType == ActionType.EDIT) {
                            foreach (GetPokerTranLstResult item in _rp.wLst) {
                                tmpGameLst.Add(new Option { KeyID = item.PokerTranRID, Title = item.RefNo + "-" + item.TableCName });
                            }
                        } else if (ParamIn.bActionType == ActionType.INSERT) {
                            foreach (GetPokerTranLstResult item in _rp.wLst.Where(x => ((x.RecStage == "OPEN"))).ToList()) {
                                tmpGameLst.Add(new Option { KeyID = item.PokerTranRID, Title = item.RefNo + "-" + item.TableCName });
                            }
                        } else {

                        }
                        GameLst.Clear();
                        GameLst = tmpGameLst;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            }
        }

        #endregion
    }

}
