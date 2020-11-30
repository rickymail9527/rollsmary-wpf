using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Model.Messages;
using RollsMary.Base.View.Popup;
using RollsMary.Helpers.SerialPort;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcAgentReferrerViewModel : ViewModelBase, IShortItem {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAgentReferrerViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();

        //Sepecial Setting for load agent use async
        public bool IsUseAsync = false;

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTREFERRER";
            ModuleTitle = "UcAgentReferrer";
        }

        #region ICommand
        private ICommand _GetReferrerCommand;
        public ICommand GetReferrerCommand {
            get {
                if (_GetReferrerCommand == null) {
                    _GetReferrerCommand = new RelayCommand<object>((param) => OnGetReferrerCommand((param as string)));
                }
                return _GetReferrerCommand;
            }
        }
        #endregion ICommand

        public void OnGetReferrerCommand(string pInputReferrerNo) {
            //__ChangeCardCodeOnly = false;

            /*
			 pInputAgentCode = null          mean LostFocus
			 pInputAgentCode have value      mean Enter
			 */
            pInputReferrerNo = pInputReferrerNo ?? wReferrerNo;
            bool cardCodeRead = false;

            if (!string.IsNullOrEmpty(pInputReferrerNo)) {
                if (pInputReferrerNo != wReferrerNo_DisPlay) {

                    wReferrerNo = pInputReferrerNo;
                    wReferrerProfileRID = 0;
                    // GetReferrerInfo();
                    MoveNext();
                }

            } else {
                ReferrerData = null;
            }
        }


        #region Function

        public void GetReferrerInfo() {
            if (wReferrerProfileRID == 0 && string.IsNullOrEmpty(wReferrerNo)) {
                ReferrerData = null;
            } else {
                IsLoadingReferrerInfo = true;
                GetAgentReferrerUCRt _rt = new GetAgentReferrerUCRt() {
                    pRowID = wReferrerProfileRID,
                    pReferrerNo = wReferrerNo ?? ""
                };
                GetAgentReferrerUCRp _rtn = __repository.GetAgentReferrerUC(_rt);
                if (_rtn.wResult != null) {
                    ReferrerData = _rtn.wResult;
                } else {
                    ReferrerData = null;
                    if (_rtn.msg != "OK") {
                        ShowMessage(DialogType.Error, _rtn.msg);
                    }
                }
                IsLoadingReferrerInfo = false;
            }
        }

        public async void GetReferrerInfoAsync() {
            if (wReferrerProfileRID == 0 && string.IsNullOrEmpty(wReferrerNo)) {
                ReferrerData = null;
            } else {
                IsLoadingReferrerInfo = true;
                GetAgentReferrerUCRt _rt = new GetAgentReferrerUCRt() {
                    pRowID = wReferrerProfileRID,
                    pReferrerNo = wReferrerNo ?? ""
                };
                GetAgentReferrerUCRp _rtn = await __repository.GetAgentReferrerUCAsync(_rt);
                if (_rtn.wResult != null) {
                    ReferrerData = _rtn.wResult;
                } else {
                    ReferrerData = null;
                    if (_rtn.msg != "OK") {
                        ShowMessage(DialogType.Error, _rtn.msg);
                    }
                }
                IsLoadingReferrerInfo = false;
            }
        }

        private void SetReferrer() {
            //__ChangeCardCodeOnly = false;
            _isCallGetReferrerInfo = false;

            if (ReferrerData == null) {
                wReferrerProfileRID = 0;
                wReferrerNo =
                ReferrerName =
                NickName =
                wReferrerNo_DisPlay =
                null;

            } else {
                wReferrerProfileRID = ReferrerData.RowID;
                wReferrerNo = ReferrerData.ReferrerNo;
                ReferrerName = ReferrerData.ReferrerName;
                NickName = ReferrerData.NickName;
                wReferrerNo_DisPlay = ReferrerData.ReferrerNo;
            }

            RaisePropertyChanged(typeof(UcAgentReferrerViewModel).Name);
        }

        #endregion Function

        #region Getter / Setter

        private GetAgentReferrer_UserControlResult _ReferrerData;

        public GetAgentReferrer_UserControlResult ReferrerData {
            get { return _ReferrerData; }
            set {
                Set(() => ReferrerData, ref _ReferrerData, value);
                SetReferrer();
                RaisePropertyChanged("");
            }
        }

        private int _wReferrerNoMinWidth = 100;
        public int wReferrerNoMinWidth { get { return _wReferrerNoMinWidth; } set { Set(() => wReferrerNoMinWidth, ref _wReferrerNoMinWidth, value); } }

        private string _ReferrerNoText = Lang.wAgentCode;
        public string ReferrerNoText { get { return _ReferrerNoText; } set { Set(() => ReferrerNoText, ref _ReferrerNoText, value); } }

        private bool _isCallGetReferrerInfo = true;

        private bool __isLoadingAgentInfo;
        public bool IsLoadingReferrerInfo {
            get { return __isLoadingAgentInfo; }
            set { Set(() => IsLoadingReferrerInfo, ref __isLoadingAgentInfo, value); }
        }


        private long _wReferrerProfileRID;
        public long wReferrerProfileRID {
            get { return _wReferrerProfileRID; }
            set {
                Set(() => wReferrerProfileRID, ref _wReferrerProfileRID, value);
                if (_isCallGetReferrerInfo) {
                    if (IsUseAsync) {
                        GetReferrerInfoAsync();

                    } else {
                        GetReferrerInfo();
                    }
                }
                _isCallGetReferrerInfo = true;
            }
        }

        private string _ReferrerNo;
        public string wReferrerNo {
            get { return _ReferrerNo; }
            set {
                Set(() => wReferrerNo, ref _ReferrerNo, value);
            }
        }

        private string _wReferrerNo_DisPlay;
        public string wReferrerNo_DisPlay {
            get { return _wReferrerNo_DisPlay; }
            set {
                Set(() => wReferrerNo_DisPlay, ref _wReferrerNo_DisPlay, value);
            }
        }

        private string _ReferrerName;
        public string ReferrerName {
            get { return _ReferrerName; }
            set {
                Set(() => ReferrerName, ref _ReferrerName, value);
            }
        }

        private string _NickName;
        public string NickName {
            get { return _NickName; }
            set {
                Set(() => NickName, ref _NickName, value);
            }
        }


        private bool _isEnabled = true;
        public bool wIsEnabled {
            get { return _isEnabled; }
            set { Set(() => wIsEnabled, ref _isEnabled, value); }
        }


        private bool _isNickNameEnabled = false;
        public bool isNickNameEnabled {
            get { return _isNickNameEnabled; }
            set { Set(() => isNickNameEnabled, ref _isNickNameEnabled, value); }
        }

        #endregion Getter / Setter


        #region Visibility
        private Visibility _isVisNickName = Visibility.Visible;
        public Visibility isVisNickName {
            get { return _isVisNickName; }
            set { Set(() => isVisNickName, ref _isVisNickName, value); }
        }

        #endregion Visibility


        public void Reset() {
            ReferrerData = null;
        }

        override public string ToString() {
            string _str = string.Empty;
            if (ReferrerData != null) {
                _str = Func.GetFormatSearchPanelTextValue(ReferrerNoText, ReferrerData.ReferrerNo);
            }
            return _str;
        }


        public ShortSearchPanelItemModel ToShortItem() {
            return new ShortSearchPanelItemModel() { ItemTitle = "", ItemValue = ReferrerName };
        }
    }
}