using GalaSoft.MvvmLight.Command;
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
using System.Data.OleDb;
using System.Linq;
using System.Threading;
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
                //IsBusy = true;
                var lst = await Task.Run(() => {
                    Thread.Sleep(200);
                    IsBusy = true;
                    string strConn = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" + fileName + "; Extended Properties=\"Excel 12.0;HDR=YES;IMEX=0\"";
                    OleDbConnection conn = new OleDbConnection(strConn);
                    conn.Open();
                    string sheet1 = conn.GetSchema("Tables").Rows[0]["TABLE_NAME"].ToString();
                    OleDbCommand oconn = new OleDbCommand("select * from [" + sheet1 + "]", conn);

                    OleDbDataReader myReader = oconn.ExecuteReader(CommandBehavior.CloseConnection);

                    List<AgentAccTypeImportModel> ImportLst = new List<AgentAccTypeImportModel>();
                    int tryParse = 0;
                    while (myReader.Read()) {
                        AgentAccTypeImportModel data = new AgentAccTypeImportModel();
                        data.AgentCode_Old = (string)myReader["戶口"].ToString();
                        data.AccountType_Org = (string)myReader["由層級（舊）"].ToString();
                        data.AccountType_New = (string)myReader["特批至至層級（新）"].ToString();
                        if (int.TryParse(myReader["級別延伸時間(月)"].ToString(), out tryParse)) {
                            data.LevelDate_ExtendMonth = tryParse;
                        }
                        if (int.TryParse(myReader["會籍延伸日期(月)"].ToString(), out tryParse)) {
                            data.MemberDate_ExtendMonth = tryParse;
                        }
                        data.SpecApprovalTypeTitle = (string)myReader["特批標示(必填)"].ToString();
                        data.Remark = (string)myReader["備註(必填)"].ToString();

                        //data.wSpecApproveType = SpecApproveTypeOptLst.Options.Where(w => w.Title == data.wSpecApproveType).FirstOrDefault()?.Key;

                        ImportLst.Add(data);
                    }

                    conn.Close();
                    return ImportLst;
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
