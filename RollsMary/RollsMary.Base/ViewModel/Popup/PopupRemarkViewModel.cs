using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model.Messages;

using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.GoogleTranslate;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopupRemarkViewModel : ViewModelBase {

        public override void Cleanup() {
            //if (AgentRemarkHisLst != null) {
            //    AgentRemarkHisLst.Clear();
            //}

            base.Cleanup();

            /*****一定要加***********************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRemarkViewModel>(TypeKey);
            /************************************************/
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();

        public PopupRemarkViewModel() {

        }

        private UcAgentLabelViewModel __UcAgentLabelVM;
        public UcAgentLabelViewModel UcAgentLabelVM {
            get {
                if (__UcAgentLabelVM == null) {
                    __UcAgentLabelVM = new UcAgentLabelViewModel();
                }
                return __UcAgentLabelVM;
            }
        }


        #region override

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPREMARK;
            ModuleTitle = DbLang.wGroupRemark;
            TitleName = DbLang.wGroupRemark;

            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
            AgentRemarkPopupMessage _agentRemarkData = ParamIn.bData as AgentRemarkPopupMessage;
            if (_agentRemarkData != null) {
                if (_agentRemarkData.AgentRemarkHisLst != null) {
                    AgentRemarkHisLst = new ObservableCollection<GetAgentRemarkHisForAgentSummayResult>(_agentRemarkData.AgentRemarkHisLst);
                } else {
                    AgentRemarkHisLst = new ObservableCollection<GetAgentRemarkHisForAgentSummayResult>();
                }

            }

            if (_agentRemarkData.AgentLabelList != null) {
                UcAgentLabelVM.AgentLabelList = new ObservableCollection<GetAgentLabelResult>(_agentRemarkData.AgentLabelList);
            } else if (!string.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {
                UcAgentLabelVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
            }
        }

        #endregion override

        #region function
        private ObservableCollection<GetAgentRemarkHisForAgentSummayResult> _AgentRemarkHisLst;
        public ObservableCollection<GetAgentRemarkHisForAgentSummayResult> AgentRemarkHisLst {
            get { return _AgentRemarkHisLst; }
            set { Set(() => AgentRemarkHisLst, ref _AgentRemarkHisLst, value); }
        }
        #endregion function

        #region ICommands

        private ICommand _CancelCommand;
        public ICommand CancelCommand {
            get {
                if (_CancelCommand == null) {
                    _CancelCommand = new RelayCommand(Run_CloseCommand);
                }
                return _CancelCommand;
            }
        }

        private ICommand _TranslateCommand;
        public ICommand TranslateCommand {
            get {
                if (_TranslateCommand == null) {
                    _TranslateCommand = new RelayCommand<object>((param) => TranslateData(param));
                }
                return _TranslateCommand;
            }
        }

        private async void TranslateData(object pRecord) {
            if (pRecord != null && pRecord is GetAgentRemarkHisForAgentSummayResult) {
                GetAgentRemarkHisForAgentSummayResult _model = (GetAgentRemarkHisForAgentSummayResult)pRecord;
                _model.wIsShowTranslate = !_model.wIsShowTranslate;
                if (_model.wIsShowTranslate) {
                    if (string.IsNullOrEmpty(_model.wTranslateRemark) && !string.IsNullOrEmpty(_model.wRemark)) {//翻譯過就不需要重新翻譯了
                        try {
                            IsBusy = true;
                            SetApiGoogleTranslateRt _rt = new SetApiGoogleTranslateRt() { pSourceStr = _model.wRemark, pTargeLang = GoogleTranslateLang.English };
                            SetApiGoogleTranslateRp _rp = await __repository.SetApiGoogleTranslate(_rt);
                            if (_rp.msg == "OK") {
                                _model.wTranslateRemark = _rp.wTargetStr;
                            } else {
                                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                            }
                        } catch (Exception _ex) {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
                        } finally {
                            IsBusy = false;
                        }
                    }

                }

            }

        }
        #endregion ICommands


    }
}
