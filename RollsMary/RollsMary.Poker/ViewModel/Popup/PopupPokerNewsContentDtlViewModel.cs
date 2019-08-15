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
using System.Windows;

namespace RollsMary.Poker.ViewModel.Popup {
    public class PopupPokerNewsContentDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (UcPhotoVM1 != null) {
                UcPhotoVM1.ClearPhoto();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupPokerInsuranceTranEditViewModel>(TypeKey);
        }

        #region private properties
        private PokerRepository _repository;
        #endregion

        #region Constructor
        public PopupPokerNewsContentDtlViewModel() {
            _repository = new PokerRepository();

        }
        #endregion

        #region properties

        private string _wLang = String.Empty;
        public string wLang {

            get { return _wLang; }
            set {

                Set(() => wLang, ref _wLang, value);
            }
        }

        private string _wTitle = String.Empty;
        public string wTitle {

            get { return _wTitle; }
            set {
                Set(() => wTitle, ref _wTitle, value);
            }
        }

        private string _wSubTitle = String.Empty;
        public string wSubTitle {

            get { return _wSubTitle; }
            set {
                Set(() => wSubTitle, ref _wSubTitle, value);
            }
        }


        private string _wDetails = String.Empty;
        public string wDetails {

            get { return _wDetails; }
            set {
                Set(() => wDetails, ref _wDetails, value);
            }
        }

        private string _wIsDefault = "N";
        public string wIsDefault {

            get { return _wIsDefault; }
            set {
                Set(() => wIsDefault, ref _wIsDefault, value);
            }
        }


        private bool _IsNew = false;
        public bool IsNew {

            get { return _IsNew; }
            set {
                Set(() => IsNew, ref _IsNew, value);
            }
        }

        private GetPokerNewsContentResult __PokerNewsContentData = new GetPokerNewsContentResult();
        public GetPokerNewsContentResult PokerNewsContentData {
            get { return __PokerNewsContentData; }
            set {
                Set(() => PokerNewsContentData, ref __PokerNewsContentData, value);
            }
        }

        private bool _IsEnabledUcPhotoVM1 = false;
        public bool IsEnabledUcPhotoVM1 {
            get { return _IsEnabledUcPhotoVM1; }
            set { Set(() => IsEnabledUcPhotoVM1, ref _IsEnabledUcPhotoVM1, value); }
        }

        private UcPhotoV2ViewModel _ucPhotoVM1;

        public UcPhotoV2ViewModel UcPhotoVM1 {
            get {
                if (_ucPhotoVM1 == null) {
                    _ucPhotoVM1 = new UcPhotoV2ViewModel(Lang.txtUploadID, FileCategory.POKERNEWS.ToString(), "Document", null, FileType.ID.ToString(), true);
                    _ucPhotoVM1.borderThickness = 0;
                    _ucPhotoVM1.IsUseWaterMark = true;
                    _ucPhotoVM1.IsAutoSave = true;
                }
                return _ucPhotoVM1;
            }
        }

        #endregion

        #region command

        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POKERNEWSCONTENTDTL;
            ModuleTitle = Lang.typePOKERINSURANCETRAN_Core;
            this.TitleName = Lang.typePOKERINSURANCETRAN_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                Set_CommandEnable(CommandLst.AddCommand, false, false);
                switch (ParamIn.bActionType) {
                    case ActionType.EDIT:
                        //  wTitleName = Lang.txtPokerAgentRollInfo_Edit;
                        PokerNewsContentData = ParamIn.bData as GetPokerNewsContentResult;
                        if (PokerNewsContentData != null) {
                            wLang = PokerNewsContentData.Lang;
                            wTitle = PokerNewsContentData.Title;
                            wSubTitle = PokerNewsContentData.Subtitle;
                            wDetails = PokerNewsContentData.Details;
                            wIsDefault = PokerNewsContentData.IsDefault.ToString();
                            UcPhotoVM1.wRefRID = PokerNewsContentData.RowID;
                            UcPhotoVM1.isVisReadOnly = Visibility.Visible;
                        }

                        IsNew = true;
                        break;
                    case ActionType.INSERT:
                        //   wTitleName = Lang.txtPokerAgentRollInfo_AddNew;
                        IsNew = false;
                        UcPhotoVM1.IsAutoSave = false;
                        UcPhotoVM1.isVisReadOnly = Visibility.Visible;
                        break;
                }
                //  Run_Base_Command(CommandLst.SearchCommand);
                base.Preload();
            }
            //  LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData(ParamIn.bActionType);
            base.Run_SaveCommand();
        }

        #endregion

        #region private function
        private async void LoadData() {
            try {
                IsBusy = true;

            } catch (Exception) {

                throw;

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

                GetPokerNewsByRowIDRt _rt = new GetPokerNewsByRowIDRt() { pPokerNewsRID = pActionType == ActionType.INSERT ? ParamIn.bRowID : PokerNewsContentData.PokerNewsRID };
                GetPokerNewsByRowIDRp _rtn = await _repository.GetPokerNewsByRowIDAsync(_rt);
                bool _PhotoSaveResult = false;

                if (_rtn.msg == "OK") {

                    GetPokerNewsByRowIDResult _PokerNewsData = _rtn.wLst.ToList().FirstOrDefault();
                    //PokerNews
                    GetPokerNewsResult _PokerNewsRt = new GetPokerNewsResult() {
                        RowID = _PokerNewsData.RowID,
                        PokerTranRID = _PokerNewsData.PokerTranRID,
                        EffectDT = _PokerNewsData.EffectDT,
                        ExpireDT = _PokerNewsData.ExpireDT,
                        PrivacyView = _PokerNewsData.PrivacyView,
                        PrivacyViewData = _PokerNewsData.PrivacyViewData,
                        NewsDT = _PokerNewsData.NewsDT,
                        IsPinTop = _PokerNewsData.IsPinTop,
                        RecStatus = _PokerNewsData.RecStatus,
                        UpdBy = _PokerNewsData.UpdBy,
                        UpdDT = _PokerNewsData.UpdDT,
                        CrtBy = _PokerNewsData.CrtBy,
                        CrtTimestamp = _PokerNewsData.CrtTimestamp,
                        RecordState = "U"
                    };

                    _PokerNewsLst.Add(_PokerNewsRt);

                    //PokerNewsContent
                    GetPokerNewsContentResult _PokerNewsContentRt = new GetPokerNewsContentResult() {
                        RowID = pActionType == ActionType.INSERT ? 0 : PokerNewsContentData.RowID,
                        PokerNewsRID = _PokerNewsData.RowID,
                        Lang = wLang,
                        Title = wTitle,
                        Subtitle = wSubTitle,
                        Details = wDetails,
                        IsDefault = Convert.ToChar(wIsDefault),
                        RecStatus = 'A',
                        UpdBy = base.UpdateUserRid ?? 0,
                        UpdDT = DateTime.UtcNow.AddHours(8),
                        CrtBy = pActionType == ActionType.INSERT ? base.UpdateUserRid ?? 0 : PokerNewsContentData.CrtBy,
                        CrtTimestamp = pActionType == ActionType.INSERT ? DateTime.UtcNow.AddHours(8) : PokerNewsContentData.CrtTimestamp,
                        RecordState = _RecordState
                    };

                    _PokerNewsContentLst.Add(_PokerNewsContentRt);

                    SetProcessPokerNewsRt _rt2 = new SetProcessPokerNewsRt() {
                        pPokerNewsInfoData = _PokerNewsLst.ToArray(),
                        pPokerNewsContentInfoData = _PokerNewsContentLst.ToArray(),
                        pPokerNewsGroupInfoData = _PokerNewsGroupLst.ToArray(),
                        bMainCompNo = LoginInfo.wCompNo
                    };

                    SetProcessPokerNewsRp _rp = await _repository.SetProcessPokerNewsAsync(_rt2);

                    if (_rp != null) {
                        if (_rp.msg == "OK") {
                            if (UcPhotoVM1.NewPhoto == true) {
                                _PhotoSaveResult = UcPhotoVM1.SaveFile(_rp.wResult.RowID.ToString(), base.UpdateUserRid);
                            }
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                            Run_CloseCommand(PopupResultType.Success);
                        } else {
                            ShowMessage(DialogType.Information, _rp.msg);
                        }
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }

        }

        private void Add_Ratio() {
            CreatePopup(typeof(View.Popup.PokerRatioView), ViewModelCode.POKERRATIOVIEW, new ModelBase() { bRowID = ParamIn.bRowID }, false);
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                switch (pFunctionCd) {

                    #endregion

                }
            }
        }
    }
}
