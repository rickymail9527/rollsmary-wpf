using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Service;
using RollsMary.VIP.View;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.VIP.ViewModel {
    public class TipsTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TipsTranLstViewModel>(TypeKey);
            //  GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        public TipsTranLstViewModel(IVipRepository pRepository) {
            __repository = pRepository;
        }

        #region "private properties"
        private IVipRepository __repository;

        #endregion "private properties"


        private ObservableCollection<GetTipsTranFilterResult> _DataSet_TipsTran_Display;
        public ObservableCollection<GetTipsTranFilterResult> DataSet_TipsTran_Display {
            get { return _DataSet_TipsTran_Display; }
            set { Set(() => DataSet_TipsTran_Display, ref _DataSet_TipsTran_Display, value); }
        }

        private ObservableCollection<GetTipsTranFilterResult> _DataSet_TipsTran;
        public ObservableCollection<GetTipsTranFilterResult> DataSet_TipsTran {
            get { return _DataSet_TipsTran; }
            set { Set(() => DataSet_TipsTran, ref _DataSet_TipsTran, value); }
        }

        private RelayCommand<object> __SetSortingCommand;

        public RelayCommand<object> SetSortingCommand {
            get {
                if (__SetSortingCommand == null) {
                   __SetSortingCommand = new RelayCommand<object>((param) => OnSetSortingCommand(param));
                }
                return __SetSortingCommand;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.UseNewStyle = true;
                    //_UcPagerVM.PageSize = 40;
                    _UcPagerVM.PageSize = 10;
                    _UcPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel();
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = TipsTranOptLst.OptionsAll, pUcList_ItemListName = Lang.global_txtStatus, pUcList_ShowType = UcListShowType.ComboBox });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Date,
                        pSeq = 2,
                        pVisibility = true,
                        pDateIsShowDate = false,
                        pDateIsShowYear = false,
                        pDateIsShowYearMth = true,
                        pDate_YearMthText = Lang.wYearMth,
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtQueryOrderNo });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Location, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtQueryRegion });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = RegionOptLst.OptionsAll, pUcList_ItemListName = Lang.txtQueryRegion, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtAgentAccount });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UsrId, pSeq = 99, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtUsrAccount });

                    _spvm.UcDateVM.HasAllYearMthLst = true;
                }
                return _spvm;
            }
        }


        private string _sort = "_Desc";
        public string Sort { get { return _sort; } set { Set(() => Sort, ref _sort, value); } }

        private ICommand __AddTipsTranCommand;
        public ICommand AddTipsTranCommand {
            get {
                if (__AddTipsTranCommand == null) {
                    __AddTipsTranCommand = new RelayCommand<object>((param) => AddTipsTranCommandAction());
                }
                return __AddTipsTranCommand;
            }
        }

        private ICommand _EditTipsTranCommand;
        public ICommand EditTipsTranCommand {
            get {
                if (_EditTipsTranCommand == null) {
                    _EditTipsTranCommand = new RelayCommand<GetTipsTranFilterResult>((param) => EditTipsTranCommandAction(param));
                }
                return _EditTipsTranCommand;
            }
        }


        #region "public function"
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TIPSTRANLST;
            ModuleTitle = Lang.txtTipsTranRecord;
            TitleName = Lang.txtTipsTranRecord;

            base.Set_ViewModel();
        }

        public override void Preload() {
            // Run_Base_Command(CommandLst.SearchCommand);
            LoadData();
            base.Preload();
        }


        public override void Run_AddCommand() {
            AddTipsTranCommandAction();
            base.Run_AddCommand();
        }


        public override void Run_SearchCommand() {
            LoadData(true);
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();
            LoadData();
            base.Run_ResetCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadData();
        }

        #endregion

        #region "private function"
        private async void LoadData(bool isSearch = false) {
            
            try {
                IsBusy = true;

                GetTipsTranFilterRt _rt = new GetTipsTranFilterRt() {
                    wYearMth = null,
                    wRefNo = null,
                    wRegion = null,
                    wTipsTranAgentID = 0,
                    wTipsTranUsrID = 0,
                    wStatus = null
                };
                if (isSearch) {
                    string search_YearMth = string.IsNullOrEmpty(_spvm.UcDateVM.wYearMth) ? null : _spvm.UcDateVM.wYearMth;
                    //string search_RefNo = string.IsNullOrEmpty(_spvm.wText2) ? null : _spvm.UcDateVM.wYearMth;
                    string search_RefNo = string.IsNullOrEmpty(_spvm.wText2) ? null : _spvm.wText2;
                    string search_Region = string.IsNullOrEmpty(_spvm.UcList2VM.SelectedValue) ? null : _spvm.UcList2VM.SelectedValue;
                    string search_AgentID = string.IsNullOrEmpty(_spvm.UcAgentCodeVM.wAgentCodeIn) ? "0" : _spvm.UcAgentCodeVM.wAgentCodeIn;
                    string search_UserID = string.IsNullOrEmpty(_spvm.UcStaffVM.wUsrRid) ? "0" : _spvm.UcStaffVM.wUsrRid;
                    string search_Status = string.IsNullOrEmpty(_spvm.UcList1VM.SelectedValue) ? null : _spvm.UcList1VM.SelectedValue;

                    _rt.wYearMth = search_YearMth;
                    _rt.wRefNo = search_RefNo;
                    _rt.wRegion = search_Region;
                    _rt.wTipsTranAgentID = Int32.Parse(search_AgentID);
                    _rt.wTipsTranUsrID = Int32.Parse(search_UserID);
                    _rt.wStatus = search_Status;
                }

               

                GetTipsTranFilterRp _rp = await __repository.GetTipsTranFilter(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {

                        ObservableCollection < GetTipsTranFilterResult > dataLst = new ObservableCollection<GetTipsTranFilterResult>(_rp.wLst);
                        foreach (GetTipsTranFilterResult data in dataLst) {
                            data.wStatus_display = TipsTranOptLst.OptionsAll.Where(a => a.Key == data.wStatus.ToString()).Select(a => a.Title).FirstOrDefault();
                            data.wPaymentMethod_display = PaymentMethodOptLst.OptionsAll.Where(a => a.Key == data.wPaymentMethod).Select(a => a.Title).FirstOrDefault();

                            data.wAgentLst_Display_ToolTips_Count_display = "+" + data.wAgentLst_Display_ToolTips_Count.ToString();
                            data.wUsrLst_Display_ToolTips_Count_display = "+" + data.wUsrLst_Display_ToolTips_Count.ToString();
                        }
                        DataSet_TipsTran = DataSet_TipsTran_Display = dataLst;
                        UcPagerVM.RecordCount = _rp.wRecordCount.GetValueOrDefault();
                        DataSetFilter(DataSet_TipsTran_Display);
                    } else {
                        if (DataSet_TipsTran != null) {
                            DataSet_TipsTran_Display.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void OnSetSortingCommand(object pData) {

            if (pData.ToString() == this.Sort.Replace("_Desc", "")) {
                if (this.Sort.Contains("_Desc"))
                    this.Sort = pData.ToString();
                else
                    this.Sort = pData.ToString() + "_Desc";

            } else {
                this.Sort = pData.ToString();
            }

            DataSetFilter(DataSet_TipsTran, true);
        }

        private void DataSetFilter(ObservableCollection<GetTipsTranFilterResult> pDataSet_AgentLst_FULL, bool pIsReload = false) {
            if (pDataSet_AgentLst_FULL != null) {

                var sortkey = typeof(GetTipsTranFilterResult).GetProperty(Sort.Replace("_Desc", ""));

                if (sortkey == null) {
                    sortkey = typeof(GetTipsTranFilterResult).GetProperty("wCurDateTime");
                }

                //if (!string.IsNullOrEmpty(AgentListStr)) {
                //    List<String> _agentList = AgentListStr.Split(',').ToList();
                //    DataSet_TipsTran = new ObservableCollection<GetTipsTranFilterResult>(pDataSet_AgentLst_FULL.Where(p => _agentList.Contains(p.wAgentCodeIn)));
                //} else {
                    //if (pIsReload) {
                    //    DataSet_TipsTran = new ObservableCollection<GetTipsTranFilterResult>(DataSet_TipsTran);
                    //} else {
                    //    DataSet_TipsTran.Clear();
                    //    UcPagerVM.RecordCount = 0;
                    //    return;
                    //}
                    //if (DataSet_AgentLst != null)
                    //  DataSet_AgentLst.Clear();
                //}

              //  UcPagerVM.RecordCount = DataSet_TipsTran.Count;

                if (Sort.Contains("_Desc")) {
                    DataSet_TipsTran_Display = new ObservableCollection<GetTipsTranFilterResult>(DataSet_TipsTran.OrderByDescending(o => sortkey.GetValue(o, null)).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
                } else {
                    DataSet_TipsTran_Display = new ObservableCollection<GetTipsTranFilterResult>(DataSet_TipsTran.OrderBy(o => sortkey.GetValue(o, null)).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
                }

               // SelectedDataSetAgent = DataSet_TipsTran.FirstOrDefault();
            }
        }

        private void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SortParam")
                Sort = _UcPagerVM.SortParam;

            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    DataSetFilter(DataSet_TipsTran, true);
                    break;
            }
        }

        private void AddTipsTranCommandAction() {
            CreatePopup(typeof(TipsTranDtlView).Module.Name, typeof(TipsTranDtlView).FullName, FunctionCd, new ModelBase() {
                bActionType = ActionType.INSERT
            }, true, ActionType.INSERT);
        }

       private void EditTipsTranCommandAction(GetTipsTranFilterResult pObject) {
            CreatePopup(typeof(TipsTranDtlView).Module.Name, typeof(TipsTranDtlView).FullName, FunctionCd, new ModelBase() {
                bActionType = ActionType.UPDATE,
                bData = pObject

            }, true, ActionType.UPDATE);
            
            
        }

   


        #endregion
    }
}
