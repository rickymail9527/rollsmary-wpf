using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopupNameCardViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupNameCardViewModel>(TypeKey);
        }

        #region Private Property
        private IBaseRepository __repository;
        private GetNameCardResult __nameCardData;
        private List<GetNameCardLstResult> __nameCardLst;
        private string __wCountry;
        private string __paramRefTable;
        private long __paramRefRid;
        private DataList<Option> __countryList;
        #endregion

        #region Constructor
        public PopupNameCardViewModel(IBaseRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region Public Property
        public string wCountry {
            get { return __wCountry; }
            set { Set(() => wCountry, ref __wCountry, value); }
        }

        public DataList<Option> CountryList {
            get { return __countryList; }
            set { Set(() => CountryList, ref __countryList, value); }
        }

        public GetNameCardResult NameCardData {
            get { return __nameCardData; }
            set {
                Set(() => NameCardData, ref __nameCardData, value);
            }
        }

        public List<GetNameCardLstResult> NameCardLst {
            get { return __nameCardLst; }
            set {
                Set(() => NameCardLst, ref __nameCardLst, value);
            }
        }

        public string ParamRefTable {
            get { return __paramRefTable; }
            set { Set(() => ParamRefTable, ref __paramRefTable, value); }
        }

        public long ParamRefRid {
            get { return __paramRefRid; }
            set { Set(() => ParamRefRid, ref __paramRefRid, value); }
        }
        #endregion

        #region Function

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPNAMECARD;
            ModuleTitle = "POPUPNAMECARD";
            TitleName = Lang.typePopupNameCard_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            ParamRefTable = (ParamIn.bData as PopupNameCardViewModel).ParamRefTable;
            ParamRefRid = (ParamIn.bData as PopupNameCardViewModel).ParamRefRid;
            Set_CommandEnable(CommandLst.SaveCommand, Convert.ToBoolean(ParamIn.bPageActionType));

            NameCardData = new GetNameCardResult() {
                wRefTable = "",
                wRefRid = 0,
                wCountry = "",
                wCompanyName = "",
                wTitle = "",
                wAddress = "",
                wPhone = "",
                wEmail = "",
                wStatus = 'A'
            };
            LoadData();
            LoadCountry();
            base.Preload();
        }

        private async void LoadData() {
            try {
                // bPageActionType : Direct Save
                if (Convert.ToBoolean(ParamIn.bPageActionType)) {
                    GetNameCardLstResult _nameCardLstData;
                    GetNameCardLstRt _rt = new GetNameCardLstRt() {
                        pRefTable = ParamRefTable,
                        pRefRid = ParamRefRid,
                        pStatus = 'A',
                        pLangCd = LoginInfo.wUsrSysLang,
                        pPageNum = 1,
                        pPageSize = int.MaxValue
                        //pPageNum = __UcPagerVM.PageNum,
                        //pPageSize = __UcPagerVM.PageSize
                    };
                    GetNameCardLstRp _u = await __repository.GetNameCardLstAsync(_rt);

                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {
                            NameCardLst = _u.wLst.ToList();
                            _nameCardLstData = _u.wLst.FirstOrDefault();

                            #region List Data to single Data
                            NameCardData.RowID = _nameCardLstData.RowID;
                            NameCardData.wRefTable = _nameCardLstData.wRefTable;
                            NameCardData.wRefRid = _nameCardLstData.wRefRid;
                            NameCardData.wCountry = _nameCardLstData.wCountry;
                            NameCardData.wCompanyName = _nameCardLstData.wCompanyName;
                            NameCardData.wTitle = _nameCardLstData.wTitle;
                            NameCardData.wAddress = _nameCardLstData.wAddress;
                            NameCardData.wPhone = _nameCardLstData.wPhone;
                            NameCardData.wEmail = _nameCardLstData.wEmail;
                            NameCardData.wStatus = _nameCardLstData.wStatus;
                            NameCardData.wUpdBy = _nameCardLstData.wUpdBy;
                            NameCardData.wUpdDt = _nameCardLstData.wUpdDt;
                            NameCardData.RecordState = _nameCardLstData.RecordState;
                            #endregion

                            wCountry = NameCardData.wCountry;

                        } else {
                            ParamIn.bActionType = ActionType.INSERT;

                            if (NameCardData != null)
                                NameCardData = new GetNameCardResult();
                        }

                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }

                } else if ((ParamIn.bData as PopupNameCardViewModel).NameCardData != null) {
                    NameCardData = (ParamIn.bData as PopupNameCardViewModel).NameCardData;
                    wCountry = NameCardData.wCountry;
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadCountry() {
            try {
                DataList<Option> _countryList = new DataList<Option>();

                if (SysInfo.mLookup != null && SysInfo.mLookup.Count > 0) {
                    foreach (mLookupModel _result in SysInfo.mLookup.Where(obj => obj.wType == "PROVI" && obj.wLang == SysInfo.LANGUAGE).OrderBy(obj => obj.wSeqNo).ThenBy(obj => obj.wTitle).ToList())
                        _countryList.Add(new Option { Title = _result.wTitle, Key = _result.wCode.ToString() });
                }

                CountryList = _countryList;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion

        #region Command
        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private void EditData(object pRecord) {
            GetNameCardLstResult _data = (pRecord as GetNameCardLstResult);
            NameCardData = new GetNameCardResult() {
                RowID = _data.RowID,
                wRefTable = _data.wRefTable,
                wRefRid = _data.wRefRid,
                wCountry = _data.wCountry,
                wCompanyName = _data.wCompanyName,
                wTitle = _data.wTitle,
                wAddress = _data.wAddress,
                wPhone = _data.wPhone,
                wEmail = _data.wEmail,
                wStatus = _data.wStatus,
                wUpdBy = _data.wUpdBy,
                wUpdDt = _data.wUpdDt,
                RecordState = _data.RecordState
            };
        }
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(wCountry)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtCountry)));
                return false;
            }
            if (string.IsNullOrEmpty(NameCardData.wCompanyName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtCompany)));
                return false;
            }
            if (string.IsNullOrEmpty(NameCardData.wTitle)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtTitle)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_CloseCommand() {
            NameCardData.wCountry = wCountry;
            ParamIn.bData = this;
            base.Run_CloseCommand();
        }

        private async void SaveData() {
            try {
                IsBusy = true;

                // Not direct save must be inserted.
                if (!Convert.ToBoolean(ParamIn.bPageActionType))
                    ParamIn.bActionType = ActionType.INSERT;

                if (ParamIn.bActionType == ActionType.INSERT) {
                    NameCardData.wRefTable = ParamRefTable;
                    NameCardData.wRefRid = ParamRefRid;
                }

                NameCardData.wCountry = wCountry;
                NameCardData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();
                NameCardData.wStatus = 'A';
                NameCardData.wUpdBy = (long)LoginInfo.wUserRid;
                NameCardData.wUpdDt = Utils.Now;

                SetNameCardRt _rt = new SetNameCardRt();
                GetNameCardResult[] _lst = new GetNameCardResult[1];
                _lst[0] = NameCardData;
                _rt.pLst = _lst;
                SetNameCardRp _rp = await __repository.SetNameCardAsync(_rt);

                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Name Card", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0 && ParamIn.bActionType == ActionType.INSERT)
                        NameCardData.RowID = (long)_rp.wLst.FirstOrDefault().RowID;

                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Name Card", ParamIn.bActionType.ToString(), _ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }
}
