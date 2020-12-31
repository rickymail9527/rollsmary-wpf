using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Service;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel.Popup;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcNameCardViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcNameCardViewModel>(TypeKey);
        }

        #region Private Property
        private string __wRefTable;
        private long? __wRefRid;
        private bool __directSave = false;
        private PopupNameCardViewModel __popupNameCardVM;
        #endregion

        #region Public Property
        public string wRefTable {
            get { return __wRefTable; }
            set {
                Set(() => wRefTable, ref __wRefTable, value);
                isEnable = isEnable;
            }
        }

        public long? wRefRid {
            get { return __wRefRid; }
            set {
                Set(() => wRefRid, ref __wRefRid, value);
                isEnable = isEnable;
            }
        }

        public bool isEnable {
            get { return ((wRefTable != null && wRefTable != "" && wRefRid != null && wRefRid != 0) || !directSave); }
            set { RaisePropertyChanged("isEnable"); }
        }

        public bool directSave {
            get { return __directSave; }
            set { Set(() => directSave, ref __directSave, value); }
        }

        public PopupNameCardViewModel PopupNameCardVM {
            get { return __popupNameCardVM; }
            set { Set(() => PopupNameCardVM, ref __popupNameCardVM, value); }
        }
        #endregion

        #region Command
        private ICommand __openNameCardCommand;

        public ICommand OpenNameCardCommand {
            get {
                if (__openNameCardCommand == null) {
                    __openNameCardCommand = new RelayCommand(OnOpenNameCardCommand);
                }
                return __openNameCardCommand;
            }
        }

        private void OnOpenNameCardCommand() {
            try {
                IsBusy = true;

                if (PopupNameCardVM == null)
                    PopupNameCardVM = new PopupNameCardViewModel(new BaseRepository());

                PopupNameCardVM.ParamRefTable = wRefTable;
                PopupNameCardVM.ParamRefRid = wRefRid ?? 0;

                ModelBase _param = new ModelBase() {
                    bData = PopupNameCardVM,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = ViewModelCode.POPUPNAMECARD,
                    bPageActionType = directSave
                };
                CreatePopup(typeof(PopupNameCardView), "", _param, true, _param.bActionType);

                PopupNameCardVM = _param.bData as PopupNameCardViewModel;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion

        #region Function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCNAMECARD;
            base.Set_ViewModel();
        }

        public void SaveNameCard() {
            if (!directSave && PopupNameCardVM != null) {
                PopupNameCardVM.ParamRefTable = wRefTable;
                PopupNameCardVM.ParamRefRid = wRefRid ?? 0;
                PopupNameCardVM.Run_SaveCommand();
            }
        }
        #endregion
    }
}
