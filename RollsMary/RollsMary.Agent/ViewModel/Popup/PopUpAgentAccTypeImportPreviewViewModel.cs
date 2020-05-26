using GalaSoft.MvvmLight.Command;
using GemBox.Spreadsheet;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Data;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.Popup {
    public class PopUpAgentAccTypeImportPreviewViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAgentContactListViewModel>(TypeKey);
        }

        private AgentRepository __repository = new AgentRepository();

        public PopUpAgentAccTypeImportPreviewViewModel() {
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPAGENTACCTYPEIMPORTPREVIEW;
            ModuleTitle = Lang.typePOPUPAGENTACCTYPEIMPORTPREVIEW_Core;
            TitleName = Lang.typePOPUPAGENTACCTYPEIMPORTPREVIEW_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                LoadImportData((string)ParamIn.bData);
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (importAccTypeLstAll == null || importAccTypeLstAll.Count() == 0) {
                ShowMessage(DialogType.Caution, Lang.txtNoData);
                return false;
            }
            if (importAccTypeLstAll.Where(w => w.ChkIsValid == "N").Count() > 0) {
                ShowMessage(DialogType.Caution, Lang.txtDataErrorCheck);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        private List<AgentAccTypeImportModel> importExcelLst;
        private List<SetProcessImportManualAgentAccountTypeV4Result> importAccTypeLstAll;

        private ObservableCollection<SetProcessImportManualAgentAccountTypeV4Result> __importAccTypeLst;
        public ObservableCollection<SetProcessImportManualAgentAccountTypeV4Result> ImportAccTypeLst { get { return __importAccTypeLst; } set { Set(() => ImportAccTypeLst, ref __importAccTypeLst, value); } }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    ////戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.ExcelImportStatusOptLst.OptionsAll,
                        pUcList_ItemListName = Lang.wStatus
                    });

                }
                if (_spvm != null) {
                    _spvm.UcAgentCodeVM.PropertyChanged -= UcAgentCodeVM_PropertyChanged;
                    _spvm.UcAgentCodeVM.PropertyChanged += UcAgentCodeVM_PropertyChanged;

                    _spvm.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
                    _spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;



                }
                return _spvm;
            }

        }

        private ICommand _ClearFilterCommand;
        public ICommand ClearFilterCommand {
            get {
                if (_ClearFilterCommand == null) {
                    _ClearFilterCommand = new RelayCommand(OnClearFilter);
                }
                return _ClearFilterCommand;
            }
        }

        private void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            //   LoadData();
            SearchData();
        }

        private void UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            SearchData();
        }

        private void SearchData() {
            if (importAccTypeLstAll != null) {

                ImportAccTypeLst = new ObservableCollection<SetProcessImportManualAgentAccountTypeV4Result>(importAccTypeLstAll.Where(w => (string.IsNullOrWhiteSpace(_spvm.UcList1VM.SelectedValue) || w.ChkIsValid == _spvm.UcList1VM.SelectedValue) && (string.IsNullOrWhiteSpace(_spvm.UcAgentCodeVM.wAgentCodeIn) || w.AgentCodeIn == _spvm.UcAgentCodeVM.wAgentCodeIn)));
            }
        }

        private void OnClearFilter() {
            _spvm.UcAgentCodeVM.wAgentCodeIn = null;
            _spvm.UcList1VM.SelectedItem = Share.Global.OptionLst.ExcelImportStatusOptLst.OptionsAll.FirstOrDefault();
        }

        private async void LoadImportData(string fileName) {
            try {
                IsBusy = true;
                //List<AgentAccTypeImportModel> lst = await Task.Run(() => RollsMary.Share.Utils.ImportFromExcelWithModelDesc<AgentAccTypeImportModel>(fileName));

                List<AgentAccTypeImportModel> lst = await Task.Run(() => {
                    List<AgentAccTypeImportModel> impLst = new List<AgentAccTypeImportModel>();
                    SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT");
                    var __excel = ExcelFile.Load(fileName);
                    ExcelWorksheet _ws = __excel.Worksheets[0];
                    for (int i = 2; i < 99999; i++) {
                        if (_ws.Cells["A" + i.ToString()].Value == null || string.IsNullOrWhiteSpace(_ws.Cells["A" + i.ToString()].Value.ToString())) {
                            break;
                        }
                        AgentAccTypeImportModel item = new AgentAccTypeImportModel();
                        item.AgentCode_Old = _ws.Cells["A" + i.ToString()].Value.ToString();
                        item.AccountType_Org = _ws.Cells["B" + i.ToString()].Value.ToString();
                        item.AccountType_New = _ws.Cells["C" + i.ToString()].Value.ToString();
                        item.LevelDate_ExtendMonth = int.Parse(_ws.Cells["D" + i.ToString()].Value.ToString());
                        item.MemberDate_ExtendMonth = int.Parse(_ws.Cells["E" + i.ToString()].Value.ToString());
                        item.SpecApprovalTypeTitle = _ws.Cells["F" + i.ToString()].Value.ToString();
                        item.Remark = _ws.Cells["G" + i.ToString()].Value.ToString();
                        impLst.Add(item);
                    }

                    return impLst;
                });



                importExcelLst = lst;
                ImportAccTypeLst = new ObservableCollection<SetProcessImportManualAgentAccountTypeV4Result>();
                if (importExcelLst.Count() > 0) {
                    SetProcessImportManualAgentAccountTypeV4Rt _rt = new SetProcessImportManualAgentAccountTypeV4Rt() { pImportData = importExcelLst.ToArray(), bMainCompNo = LoginInfo.wCompNo, pIsPreview = true, pUpdBy = base.UpdateUserRid ?? 0 };
                    SetProcessImportManualAgentAccountTypeV4Rp _rp = await __repository.SetProcessImportManualAgentAccountTypeV4(_rt);
                    if (_rp.msg == "OK") {
                        importAccTypeLstAll = _rp.wLst.ToList();
                        ImportAccTypeLst = new ObservableCollection<SetProcessImportManualAgentAccountTypeV4Result>(importAccTypeLstAll);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                    }
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private async void SaveData() {
            try {
                IsBusy = true;
                SetProcessImportManualAgentAccountTypeV4Rt _rt = new SetProcessImportManualAgentAccountTypeV4Rt() { pImportData = importExcelLst.ToArray(), bMainCompNo = LoginInfo.wCompNo, pIsPreview = false, pUpdBy = base.UpdateUserRid ?? 0 };
                SetProcessImportManualAgentAccountTypeV4Rp _rp = await __repository.SetProcessImportManualAgentAccountTypeV4(_rt);
                if (_rp.msg == "OK") {
                    //importAccTypeLstAll = _rp.wLst.ToList();
                    //ImportAccTypeLst = new ObservableCollection<SetProcessImportManualAgentAccountTypeV4Result>(importAccTypeLstAll);
                    Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsBusy = false;
            }
        }
    }
}
