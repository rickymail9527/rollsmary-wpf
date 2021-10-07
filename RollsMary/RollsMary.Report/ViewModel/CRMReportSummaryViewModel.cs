using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Helpers;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Report.CRMReportService;
using RollsMary.Report.Helpers;
using RollsMary.Report.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Reflection;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Report.ViewModel {

    public class CRMReportSummaryViewModel : MvvmObserver {

        public override void Cleanup() {

            //Clean all the vm which u use in this vm
            if (__ucCompanyVM != null)
                __ucCompanyVM.Cleanup();
            if (ucAgentCdVM != null)
                ucAgentCdVM.Cleanup();
            if (ucAgentCd_I_VM != null)
                ucAgentCd_I_VM.Cleanup();
            if (__ucLevelSetVM != null)
                __ucLevelSetVM.Cleanup();
            if (ucDateTimePeriodVM != null)
                ucDateTimePeriodVM.Cleanup();
            if (__ucRbtDateVM != null)
                __ucRbtDateVM.Cleanup();
            if (__ucRbtDateShiftVM != null)
                __ucRbtDateShiftVM.Cleanup();
            if (__ucDepSearchVM != null)
                __ucDepSearchVM.Cleanup();
            if (__ucCustVM != null)
                __ucCustVM.Cleanup();
            if (__ucAgentSummaryLabelVM != null)
                __ucAgentSummaryLabelVM.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMReportSummaryViewModel>(TypeKey);
        }

        private ICRMReportRepository repository;

        private List<GetParamListResult> paramList;

        #region private properties



        private bool __isToggleClicked = false;

        private bool __isShowTextBox;
        private bool __isShowDatePicker;

        private bool __isShowListBox;

        private bool __isShowMutiCheckList;
        private bool __isShowCheckBox;
        private bool __isShowUC_COMP;

        private bool __isShowUC_LEVELSET;

        private bool __isShowUC_DATE_DR;
        private bool __isShowUC_DATE;
        private bool __isShowUC_DEPSEARCH;

        private bool __isShowRbtUC_DATE_S;
        private bool __isShowRbtUC_DATE;
        private bool __isCheckDATE_P;
        private bool __isCheckDATE_S;
        private bool __isCheckDATE;
        private bool __isShowUCIntRange;
        private bool __isShowUC_CUST;
        private bool __isShowUC_FXRATE;
        private bool __isShowUC_LABEL;

        private bool __isShowTitle = false;



        private string __crtFunCd;



        private ScrollViewer __scrollViewer;
        private List<ListBox> __listBoxList = new List<ListBox>();
        private string __lastSysGroup = string.Empty;

        #endregion private properties

        public CRMReportSummaryViewModel(ICRMReportRepository repository) {
            this.repository = repository;

            this.InitData();
            this.ResetVisibility();
        }

        public void ReportSummaryView_Loaded(object sender, RoutedEventArgs e) {
            this.LoadReportLstData();
        }

        public void ReportListBox_SelectionChanged(GetCRMReportLstResult reportItem) {
            if (reportItem != null) {
                this.ResetVisibility();
                this.FunctionCd = reportItem.wFunctionCd;
                this.IsShowTitle = true;

                this.Set_CommandEnable(CommandLst.PrintCommand, ConstantString.CHECKBOXVALUE_Y.Equals(reportItem.wCanPrint));
                this.Set_CommandEnable(CommandLst.ExportCommand, ConstantString.CHECKBOXVALUE_Y.Equals(reportItem.wCanExport));

                this.LoadParamData(reportItem.wFunctionCd);
            } else {
                this.ResetVisibility();
                this.FunctionCd = null;
                this.ReportTitleName = Lang.statusPlsSelect + Lang.txtReport;

                this.Set_CommandEnable(CommandLst.PrintCommand, false);
                this.Set_CommandEnable(CommandLst.ExportCommand, false);
            }
        }

        #region override
        public override bool Before_PrintCommand() {
            SearchStr = GetUrlParamters();
            if (string.IsNullOrEmpty(SearchStr)) {
                return false;
            }
            return base.Before_PrintCommand();
        }

        public override void Run_PrintCommand() {
            try {
                Call_ActiveReport(GetUrlParamters(), __crtFunCd);
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception) {
                throw;
            }
            base.Run_PrintCommand();
        }

        public override bool Before_ExportCommand() {
            SearchStr = GetUrlParamters();
            if (string.IsNullOrEmpty(SearchStr)) {
                return false;
            }
            return base.Before_ExportCommand();
        }

        public override void Run_ExportCommand() {
            try {
                ExportExcelReport(GetUrlParamters(), __crtFunCd);
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception) {
                throw;
            }
            base.Run_ExportCommand();
        }

        public override void Run_ResetCommand() {
            try {
                ResetData();
                LoadParamData(__crtFunCd);
            } catch (Exception) {
                throw;
            }
            base.Run_ResetCommand();
        }

        private void ResetData() {
            InsertTextBoxs.Clear();
            InsertDatePickers.Clear();
            InsertComboBoxs.Clear();
            InsertAutoCompleteTextBoxs.Clear();
            InsertListBoxs.Clear();
            InsertMutiListBoxs.Clear();
            InsertMutiCheckList.Clear();
            InsertCheckBoxs.Clear();
            InsertDates.Clear();
            InsertUcDateTimePeriodList.Clear();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COMPANY_REPORT;
            TitleName = Lang.txtReport;
            ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        #endregion

        #region private functions
        private void InitData() {
            isFilterParamVisible = false;
            __listBoxList = new List<ListBox>();
            reportItems = new ObservableCollection<GetCRMReportLstResult>();
            //__paramList = new List<GetParamListResult>();
            insertTextBoxs = new ObservableCollection<InsertTextBox>();
            insertDatePickers = new ObservableCollection<InsertDatePicker>();
            insertComboBoxs = new ObservableCollection<InsertComboBox>();
            insertMComboBoxs = new ObservableCollection<InsertMComboBox>();
            insertAutoCompleteTextBoxs = new ObservableCollection<InsertAutoCompleteTextBox>();
            insertListBoxs = new ObservableCollection<InsertListBox>();
            insertMutiListBoxs = new ObservableCollection<InsertListBox>();
            insertMutiCheckList = new ObservableCollection<InsertListBox>();
            insertCheckBoxs = new ObservableCollection<InsertCheckBox>();
            insertDates = new ObservableCollection<InsertDate>();
            insertUcDateTimePeriodList = new ObservableCollection<InsertUcDateTimePeriodVM>();
            insertUcIntRangeList = new ObservableCollection<InsertUcIntRangeVM>();
            __cbSource = new List<Option>();
            __crtFunCd = String.Empty;
        }

        private void ResetVisibility() {
            IsShowTextBox = false;
            InsertTextBoxs.Clear();

            IsShowDatePicker = false;
            InsertDatePickers.Clear();

            IsComboBoxVisible = false;
            InsertComboBoxs.Clear();

            IsMComboBoxVisible = false;
            InsertMComboBoxs.Clear();

            IsAutoCompleteTextBoxVisible = false;
            InsertAutoCompleteTextBoxs.Clear();

            IsShowListBox = false;
            InsertListBoxs.Clear();

            IsMutiListBoxVisible = false;
            InsertMutiListBoxs.Clear();

            IsShowMutiCheckList = false;
            InsertMutiCheckList.Clear();

            IsShowCheckBox = false;
            InsertCheckBoxs.Clear();

            IsShowUC_DATE = false;
            InsertDates.Clear();

            IsShowUC_COMP = false;
            IsUC_AGENTVisible = false;
            IsUC_AGENT_IVisible = false;
            IsShowUC_LEVELSET = false;
            IsUC_DATE_PVisible = false;
            IsShowUC_DATE_DR = false;
            InsertUcDateTimePeriodList.Clear();
            InsertUcIntRangeList.Clear();
            IsShowUC_DEPSEARCH = false;
            IsShowRbtUC_DATE = false;
            IsShowRbtUC_DATE_S = false;
            IsCheckDATE = false;
            IsCheckDATE_S = false;
            IsCheckDATE_P = false;
            IsShowUCIntRange = false;
            IsShowUC_CUST = false;
            IsShowUC_FXRATE = false;
            IsShowUC_LABEL = false;

            UcCompanyVM = null;
            UcAgentCdVM = null;
            UcAgentCd_I_VM = null;
            UcLevelSetVM = null;
            UcDateTimePeriodVM = null;
            UcRbtDateVM = null;
            UcRbtDateShiftVM = null;
            UcDepSearchVM = null;
            UcCustVM = null;
            UcAgentSummaryLabelVM = null;

        }

        private string GetReportTitleName(string functionCd) {
            return Utils.GetLangByKey("type" + functionCd + "_CRMReport");
        }

        private string GetLabelName(string labelKey) {
            return string.IsNullOrWhiteSpace(labelKey) ? String.Empty : Utils.GetLangByKey(labelKey);
        }

        private async void LoadReportLstData() {
            try {
                var response = await this.repository.GetReportList();
                if (response.msg == "OK") {
                    var list = response.wLst?.ToList();

                    if (list != null) {
                        list.ForEach(item => item.Title = this.GetReportTitleName(item.wFunctionCd));
                        this.ReportItems = new ObservableCollection<GetCRMReportLstResult>(list);
                    }
                } else {
                    this.ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + response.msg);
                }
            } catch (Exception e) {
                LogFatal(e.Message);
                this.ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        /// <summary>
        /// async 從db取得Data & 將Data加載頁面參數
        /// </summary>
        /// <param name="pFunctionCd">需要Load的functionCode</param>
        private async void LoadParamData(string pFunctionCd) {
            try {
                this.IsBusy = true;
                //async 從db取得數據   
                var response = await this.repository.GetFilterParamLst(pFunctionCd);
                //Fix Click多次的數據與選擇不一致的問題
                //FunctionCd =左邊選擇的，pFunctionCd=Get的數據,  一致才加載頁面&初始Report code, Title
                if (FunctionCd == pFunctionCd) {
                    //__crtFunCd為Report匯出引用的Code
                    __crtFunCd = pFunctionCd;
                    // 加Title  
                    this.ReportTitleName = this.GetReportTitleName(pFunctionCd);
                    //清空右邊的頁面
                    this.ResetVisibility();

                    //真正加載頁面參數
                    if (response.msg == "OK") {
                        if (response.wLst?.Any() == true) {
                            this.paramList = response.wLst.ToList();
                            this.ResolveFunctionParam(pFunctionCd, this.paramList);
                            this.IsFilterParamVisible = true;
                        } else {
                            this.IsFilterParamVisible = false;
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + response.msg);
                    }
                }
            } catch (Exception e) {
                LogFatal(e.Message);
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        //解析參數類型
        private void ResolveFunctionParam(string pFunctionCd, IEnumerable<GetParamListResult> @params) {
            if (@params?.Any() == true) {
                foreach (var param in @params) {
                    ParamType paramType = Utils.ParseEnum<ParamType>(param.wParamType);
                    switch (paramType) {
                        case ParamType.TEXTBOX:
                            this.InsertTextBoxs.Add(new InsertTextBox {
                                wDesc = string.IsNullOrWhiteSpace(param.wDesc) ? null : string.Format("({0})", param.wDesc),
                                wParamName = param.wParamName,
                                wTextBlock = this.GetLabelName(param.wLabelName),
                                wInputValidation = param.wInputValidation
                            });
                            this.IsShowTextBox = true;
                            break;
                        case ParamType.DATEPICKER:
                            this.InsertDatePickers.Add(new InsertDatePicker {
                                wDesc = string.IsNullOrWhiteSpace(param.wDesc) ? String.Empty : string.Format("({0})", param.wDesc),
                                wParamName = param.wParamName,
                                wTextBlock = this.GetLabelName(param.wLabelName),
                                wDate = DateTime.Now
                            });
                            this.IsShowDatePicker = true;
                            break;
                        case ParamType.COMBOBOX:
                            this.InsertComboBoxs.Add(new InsertComboBox {
                                wDesc = string.IsNullOrWhiteSpace(param.wDesc) ? String.Empty : string.Format("({0})", param.wDesc),
                                wParamName = param.wParamName,
                                wTextBlock = this.GetLabelName(param.wLabelName),
                                wComboBoxOption = GetOptions(param.wHasAllOption.ToString(), param.wSource)
                            });
                            this.IsComboBoxVisible = true;
                            break;
                        case ParamType.MCOMBOBOX:
                            this.InsertMComboBoxs.Add(new InsertMComboBox {
                                wDesc = string.IsNullOrWhiteSpace(param.wDesc) ? String.Empty : string.Format("({0})", param.wDesc),
                                wParamName = param.wParamName,
                                wTextBlock = this.GetLabelName(param.wLabelName),
                                ComboBoxOptions = GetOptions(param.wHasAllOption.ToString(), param.wSource)
                            });
                            this.IsMComboBoxVisible = true;
                            break;
                        case ParamType.AC_TEXTBOX:
                            this.InsertAutoCompleteTextBoxs.Add(new InsertAutoCompleteTextBox {
                                wDesc = string.IsNullOrWhiteSpace(param.wDesc) ? String.Empty : string.Format("({0})", param.wDesc),
                                wParamName = param.wParamName,
                                wTextBlock = this.GetLabelName(param.wLabelName),
                                wAutoCompleteTextBoxOptions = GetOptions(param.wHasAllOption.ToString(), param.wSource)
                            });
                            this.IsAutoCompleteTextBoxVisible = true;
                            break;
                        case ParamType.LISTBOX:
                            this.InsertListBoxs.Add(new InsertListBox {
                                wDesc = string.IsNullOrWhiteSpace(param.wDesc) ? String.Empty : string.Format("({0})", param.wDesc),
                                wParamName = param.wParamName,
                                wTextBlock = this.GetLabelName(param.wLabelName),
                                wListBoxOption = GetOptions(param.wHasAllOption.ToString(), param.wSource)
                            });
                            this.IsShowListBox = true;
                            break;
                        case ParamType.MLISTBOX:
                            var list = new InsertListBox {
                                wDesc = string.IsNullOrWhiteSpace(param.wDesc) ? String.Empty : string.Format("({0})", param.wDesc),
                                wParamName = param.wParamName,
                                wTextBlock = this.GetLabelName(param.wLabelName),
                                wListBoxOption = GetOptions(param.wHasAllOption.ToString(), param.wSource)
                            };
                            list.wSelectOption = this.SelectOption(list.wListBoxOption, param.wSource);
                            //要求櫃檯全選
                            //建議在mParam表添加一個字段：wSelectAll（是否全部選中）
                            if (list.wTextBlock == Lang.wStrCntRequestedForBooking)
                                list.wListBoxOption.ForEach(item => item.IsSelected = true);
                            else if (list.wTextBlock == Lang.txtBookingType)//全選預訂類型
                                list.wListBoxOption.ForEach(item => item.IsSelected = true);

                            this.InsertMutiListBoxs.Add(list);
                            this.IsMutiListBoxVisible = true;
                            break;
                        case ParamType.MCHECKLIST:
                            this.InsertMutiListBoxs.Add(new InsertListBox {
                                wDesc = string.IsNullOrWhiteSpace(param.wDesc) ? String.Empty : string.Format("({0})", param.wDesc),
                                wParamName = param.wParamName,
                                wTextBlock = this.GetLabelName(param.wLabelName),
                                wListBoxOption = GetOptions(param.wHasAllOption.ToString(), param.wSource)
                            });
                            IsMutiListBoxVisible = true;
                            break;
                        case ParamType.CHECKBOX:
                            this.InsertCheckBoxs.Add(new InsertCheckBox {
                                wDesc = string.IsNullOrWhiteSpace(param.wDesc) ? String.Empty : string.Format("({0})", param.wDesc),
                                wParamName = param.wParamName,
                                wTextBlock = this.GetLabelName(param.wLabelName),
                            });
                            IsShowCheckBox = true;
                            break;
                        case ParamType.UC_COMP_L:
                        case ParamType.UC_COMP_D:
                        case ParamType.UC_DISTIC:
                            bool _isShowDropDownComp = paramType.Equals(ParamType.UC_COMP_D);
                            string[] _reportShowCurrCodeFilter = new string[6] { "ROLLING1RPT", "ROLLING2RPT", "ROLLING2RPT_DICJ", "RROLLINGLISTDTLRPT", "RROLLINGDAILYRPT", "RBUSINESSRPT" };
                            string[] _reportShowFilter = new string[5] { "ROLLING1RPT", "ROLLING2RPT", "ROLLING2RPT_DICJ", "RROLLINGLISTDTLRPT", "RROLLINGDAILYRPT" };
                            bool _showUcCompanyCurrCodeFilter = _reportShowCurrCodeFilter.Contains(pFunctionCd);
                            bool _showUcCompanyAdvFilter = _reportShowFilter.Contains(pFunctionCd);
                            if (UcCompanyVM == null)

                                UcCompanyVM = new UcCompanyViewModel() {
                                    IsShowComp = false,
                                    IsShowCage = !paramType.Equals(ParamType.UC_DISTIC),
                                    IsShowDropDownComp = _isShowDropDownComp,
                                    IsShowCurrCode = _showUcCompanyCurrCodeFilter,
                                    IsShowChipCode = _showUcCompanyAdvFilter,
                                    IsShowChipType = _showUcCompanyAdvFilter,
                                    IsShowPlayType = _showUcCompanyAdvFilter,
                                    IsShowDoubleIdentity = _showUcCompanyAdvFilter
                                };
                            this.IsShowUC_COMP = true;
                            break;
                        case ParamType.UC_AGENT:
                            if (UcAgentCdVM == null) UcAgentCdVM = new UcAgentViewModel() { wAgentCodeText = Utils.GetLangByKey(param.wLabelName) };
                            //2021-02-26, OP#42671, 戶口卡消費及部門功能解除不活躍限制 -- Add "CHECKBOOKINGEXPENSERPT"
                            if (pFunctionCd == "CHECKBOOKINGEXPENSERPT" ) {
                                UcAgentCdVM.IncludeTerminate = "Y";
                            }
                            this.IsUC_AGENTVisible = true;
                            break;
                        case ParamType.UC_AGENT_I:
                            if (UcAgentCd_I_VM == null) UcAgentCd_I_VM = new UcAgentViewModel() { wAgentCodeText = Utils.GetLangByKey(param.wLabelName) };
                            if (pFunctionCd == "CHECKBOOKINGEXPENSERPT") {
                                UcAgentCd_I_VM.IncludeTerminate = "Y";
                            }
                            this.IsUC_AGENT_IVisible = true;
                            break;
                        case ParamType.UC_LVLSET:
                            if (UcLevelSetVM == null) UcLevelSetVM = new UcLevelSetViewModel();
                            this.IsShowUC_LEVELSET = true;
                            break;
                        case ParamType.UC_DATE_DR:
                            this.InsertUcDateTimePeriodList.Add(new InsertUcDateTimePeriodVM() {
                                wDesc = string.IsNullOrWhiteSpace(param.wDesc) ? String.Empty : string.Format("({0})", param.wDesc),
                                wParamName = param.wParamName,
                                UcDateTimePeriodVM = new UcDateTimePeriodViewModel() {
                                    IsShowDateShift = false,
                                    IsShowTime = false,
                                    HasAllCompShift = param.wHasAllOption.ToString().Equals(ConstantString.CHECKBOXVALUE_Y),
                                    wIsEnabled = true,
                                    txtDate = Utils.GetLangByKey(param.wLabelName)
                                }
                            });
                            IsShowUC_DATE_DR = true;
                            break;
                        case ParamType.UC_DATE_P:
                        case ParamType.UC_DATE_PT:
                        case ParamType.UC_DATE_PD:
                            bool isShowDateShift = paramType.Equals(ParamType.UC_DATE_P) || paramType.Equals(ParamType.UC_DATE_PD);
                            bool isShowTime = paramType.Equals(ParamType.UC_DATE_P);
                            if (UcDateTimePeriodVM == null) {
                                UcDateTimePeriodVM = new UcDateTimePeriodViewModel() {
                                    IsShowDateShift = isShowDateShift,
                                    IsShowTime = isShowTime,
                                    HasAllCompShift = param.wHasAllOption.ToString().Equals(ConstantString.CHECKBOXVALUE_Y),
                                    wIsEnabled = true,
                                    ShowToDate = false,
                                };

                                if (param.wInputValidation != "NoShowTDate")
                                    UcDateTimePeriodVM.ShowToDate = param.wParamName.Contains("TDate");

                                if (!isShowDateShift && param.wIsNull != 'Y') {
                                    if (pFunctionCd == "DEPTREQUESTROOMROLLINGRPT") {
                                        UcDateTimePeriodVM.wFmDate = DateTime.Today.AddDays(-7);
                                        UcDateTimePeriodVM.wToDate = DateTime.Today.AddDays(-1);
                                        UcDateTimePeriodVM.txtDate = Utils.GetLangByKey(param.wLabelName);
                                    } else {
                                        UcDateTimePeriodVM.wFmDate = DateTime.Today.AddDays(-1);
                                        UcDateTimePeriodVM.wToDate = DateTime.Today.AddDays(-1);
                                        UcDateTimePeriodVM.txtDate = Utils.GetLangByKey(param.wLabelName);
                                    }
                                }
                                if (paramType.Equals(ParamType.UC_DATE_PD)) {
                                    //IsShowTime= false會去掉日期時間，加上這一句，再初始化日期
                                    UcDateTimePeriodVM.wDateShift = UcDateTimePeriodVM.wDateShift;
                                }
                            }
                            this.IsUC_DATE_PVisible = true;
                            break;
                        case ParamType.UC_DATE:
                            InsertDates.Add(new InsertDate() {
                                wDesc = string.IsNullOrWhiteSpace(param.wDesc) ? String.Empty : string.Format("({0})", param.wDesc),
                                wParamName = param.wParamName,
                                UcDateVM = new UcDateViewModel() {
                                    IsShowYear = false,
                                    IsShowDate = false,
                                    IsShowYearMth = true,
                                    HasAllYearMthLst = param.wHasAllOption.ToString().Equals(ConstantString.CHECKBOXVALUE_Y),
                                    wYearMthText = Utils.GetLangByKey(param.wLabelName)
                                }
                            });
                            this.IsShowUC_DATE = true;
                            break;
                        case ParamType.UC_DATE_R:
                        case ParamType.UC_DATE_RA:
                            isShowDateShift = paramType.Equals(ParamType.UC_DATE_RA);
                            if (UcDateTimePeriodVM == null) UcDateTimePeriodVM = new UcDateTimePeriodViewModel() { wIsEnabled = false, IsShowDateShift = isShowDateShift, IsShowTime = isShowDateShift };
                            if (UcRbtDateVM == null)
                                UcRbtDateVM = new UcDateViewModel() {
                                    IsShowYear = false,
                                    IsShowDate = false,
                                    IsShowYearMth = true,
                                    wIsEnabled = false
                                };
                            if (UcRbtDateShiftVM == null) UcRbtDateShiftVM = new UcDateShiftViewModel() { wIsEnabled = false };
                            IsShowRbtUC_DATE_S = paramType.Equals(ParamType.UC_DATE_RA);
                            if (IsShowRbtUC_DATE_S)
                                IsCheckDATE_S = true;
                            else
                                IsCheckDATE = true;

                            this.IsShowRbtUC_DATE = true;
                            break;

                        case ParamType.UC_DEPS_D:
                        case ParamType.UC_DEPS_V:
                            bool _isShowDay = paramType.Equals(ParamType.UC_DEPS_D);
                            if (UcDepSearchVM == null) UcDepSearchVM = new UcDepositSearchViewModel() { IsShowDay = _isShowDay, IsShowVoucher = !_isShowDay };
                            this.IsShowUC_DEPSEARCH = true;
                            break;
                        case ParamType.UC_INT_RA:
                            this.InsertUcIntRangeList.Add(new InsertUcIntRangeVM() {
                                wDesc = string.IsNullOrWhiteSpace(param.wDesc) ? String.Empty : string.Format("({0})", param.wDesc),
                                wParamName = param.wParamName,
                                UcIntRangeVM = new UcIntRangeViewModel {
                                    IntRangeText = Utils.GetLangByKey(param.wLabelName)
                                }
                            });
                            this.IsShowUCIntRange = true;
                            break;
                        case ParamType.UC_CUST:
                            if (pFunctionCd == "CHIPSTORE2RPT" || pFunctionCd == "CHIPSTORE1RPT" || pFunctionCd == "RCHIPTRANRPT") {
                                if (UcCustVM == null)
                                    UcCustVM = new UcCustomerIDViewModel {
                                        wCustomerText = Utils.GetLangByKey(param.wLabelName),
                                    };
                                this.IsShowUC_CUST = true;
                            }
                            break;
                        case ParamType.UC_FXRATE:
                            if (UcMthEndFxRateVM == null) {
                                UcMthEndFxRateVM = new UcMthEndFxRateViewModel() {
                                    wType = MthEndFxRateType.ACCT_WL.ToString()
                                };
                            }
                            this.IsShowUC_FXRATE = true;
                            break;
                        case ParamType.UC_LABEL:
                            if (UcAgentSummaryLabelVM == null) {
                                UcAgentSummaryLabelVM = new UcAgentLabelListViewModel();
                                UcAgentSummaryLabelVM.SetLabels(RollsMary.Share.Global.OptionLst.AgentLabelLst.Options);
                            }
                            this.IsShowUC_LABEL = true;
                            break;
                        case ParamType.UC_LABEL_C:
                            if (UcAgentSummaryLabelVM == null) {
                                UcAgentSummaryLabelVM = new UcAgentLabelListViewModel();
                                UcAgentSummaryLabelVM.SetLabels(RollsMary.Share.Global.OptionLst.AgentCreditLabelLst.Options);
                            }
                            this.IsShowUC_LABEL = true;
                            break;
                        default:
                            break;
                    }
                }
            }
        }
        #endregion

        #region commands

        public RelayCommand GroupItemRightCommand { get; set; }
        public RelayCommand<object> ScrollViewerLoadedCommand { get; set; }
        public RelayCommand<object> ListBoxPreviewMouseWheelCommand { get; set; }
        public RelayCommand<object> ListBoxLoadedCommand { get; set; }

        public RelayCommand SelectReportCommand { get; set; }
        public RelayCommand ResetReportCommand { get; set; }
        public RelayCommand ResetExpendCommand { get; set; }


        #endregion commands

        #region  filters
        private ObservableCollection<InsertTextBox> insertTextBoxs;
        public ObservableCollection<InsertTextBox> InsertTextBoxs {
            get { return insertTextBoxs; }
            set { this.SetValue(ref insertTextBoxs, value); }
        }

        private ObservableCollection<InsertDatePicker> insertDatePickers;
        public ObservableCollection<InsertDatePicker> InsertDatePickers {
            get { return insertDatePickers; }
            set { this.SetValue(ref insertDatePickers, value); }
        }

        private ObservableCollection<InsertComboBox> insertComboBoxs;
        public ObservableCollection<InsertComboBox> InsertComboBoxs {
            get { return insertComboBoxs; }
            set { this.SetValue(ref insertComboBoxs, value); }
        }

        private ObservableCollection<InsertMComboBox> insertMComboBoxs;
        public ObservableCollection<InsertMComboBox> InsertMComboBoxs {
            get { return insertMComboBoxs; }
            set { this.SetValue(ref insertMComboBoxs, value); }
        }

        private ObservableCollection<InsertAutoCompleteTextBox> insertAutoCompleteTextBoxs;
        public ObservableCollection<InsertAutoCompleteTextBox> InsertAutoCompleteTextBoxs {
            get { return insertAutoCompleteTextBoxs; }
            set { this.SetValue(ref insertAutoCompleteTextBoxs, value); }
        }

        private ObservableCollection<InsertListBox> insertListBoxs;
        public ObservableCollection<InsertListBox> InsertListBoxs {
            get { return insertListBoxs; }
            set { this.SetValue(ref insertListBoxs, value); }
        }

        private ObservableCollection<InsertListBox> insertMutiListBoxs;
        public ObservableCollection<InsertListBox> InsertMutiListBoxs {
            get { return insertMutiListBoxs; }
            set { this.SetValue(ref insertMutiListBoxs, value); }
        }

        private ObservableCollection<InsertListBox> insertMutiCheckList;
        public ObservableCollection<InsertListBox> InsertMutiCheckList {
            get { return insertMutiCheckList; }
            set { this.SetValue(ref insertMutiCheckList, value); }
        }

        private ObservableCollection<InsertCheckBox> insertCheckBoxs;
        public ObservableCollection<InsertCheckBox> InsertCheckBoxs {
            get { return insertCheckBoxs; }
            set { this.SetValue(ref insertCheckBoxs, value); }
        }

        private ObservableCollection<InsertDate> insertDates;
        public ObservableCollection<InsertDate> InsertDates {
            get { return insertDates; }
            set { this.SetValue(ref insertDates, value); }
        }

        private ObservableCollection<InsertUcDateTimePeriodVM> insertUcDateTimePeriodList;
        public ObservableCollection<InsertUcDateTimePeriodVM> InsertUcDateTimePeriodList {
            get { return insertUcDateTimePeriodList; }
            set { this.SetValue(ref insertUcDateTimePeriodList, value); }
        }

        private ObservableCollection<InsertUcIntRangeVM> insertUcIntRangeList;
        public ObservableCollection<InsertUcIntRangeVM> InsertUcIntRangeList {
            get { return insertUcIntRangeList; }
            set { this.SetValue(ref insertUcIntRangeList, value); }
        }
        #endregion

        #region visible
        //是否顯示篩選參數
        private bool isFilterParamVisible;
        public bool IsFilterParamVisible {
            get { return isFilterParamVisible; }
            set { this.SetValue(ref isFilterParamVisible, value); }
        }

        //是否顯示“戶口”篩選條件
        private bool isUC_AGENTVisible;
        public bool IsUC_AGENTVisible {
            get { return isUC_AGENTVisible; }
            set { this.SetValue(ref isUC_AGENTVisible, value); }
        }

        private bool isUC_AGENT_IVisible;
        public bool IsUC_AGENT_IVisible {
            get { return isUC_AGENT_IVisible; }
            set { this.SetValue(ref isUC_AGENT_IVisible, value); }
        }

        //日期範圍
        private bool isUC_DATE_PVisible;
        public bool IsUC_DATE_PVisible {
            get { return isUC_DATE_PVisible; }
            set { this.SetValue(ref isUC_DATE_PVisible, value); }
        }

        //是否顯示多選列表
        private bool isMutiListBoxVisible;
        public bool IsMutiListBoxVisible {
            get { return isMutiListBoxVisible; }
            set { this.SetValue(ref isMutiListBoxVisible, value); }
        }

        //是否顯示下拉列表
        private bool isComboBoxVisible;
        public bool IsComboBoxVisible {
            get { return isComboBoxVisible; }
            set { this.SetValue(ref isComboBoxVisible, value); }
        }

        //是否顯示關聯下拉列表
        private bool isMComboBoxVisible;
        public bool IsMComboBoxVisible {
            get { return isMComboBoxVisible; }
            set { this.SetValue(ref isMComboBoxVisible, value); }
        }

        // 是否顯示AutoCompleteTextBox
        private bool isAutoCompleteTextBoxVisible;
        public bool IsAutoCompleteTextBoxVisible {
            get { return isAutoCompleteTextBoxVisible; }
            set { this.SetValue(ref isAutoCompleteTextBoxVisible, value); }
        }
        #endregion

        #region datacontext
        //報表類型
        private ObservableCollection<GetCRMReportLstResult> reportItems;
        public ObservableCollection<GetCRMReportLstResult> ReportItems {
            get { return reportItems; }
            set { this.SetValue(ref reportItems, value); }
        }

        //戶口
        private UcAgentViewModel ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get { return ucAgentCdVM; }
            set { this.SetValue(ref ucAgentCdVM, value); }
        }

        private UcAgentViewModel ucAgentCd_I_VM;
        public UcAgentViewModel UcAgentCd_I_VM {
            get { return ucAgentCd_I_VM; }
            set { this.SetValue(ref ucAgentCd_I_VM, value); }
        }

        //日期範圍
        private UcDateTimePeriodViewModel ucDateTimePeriodVM;
        public UcDateTimePeriodViewModel UcDateTimePeriodVM {
            get { return ucDateTimePeriodVM; }
            set { this.SetValue(ref ucDateTimePeriodVM, value); }
        }
        #endregion

        #region getters and setters
        //當前選中報表命名
        private string reportTitleName;
        public string ReportTitleName {
            get { return reportTitleName; }
            set { this.SetValue(ref reportTitleName, value); }
        }


        /*************************************/
        private GetCRMReportLstResult __SelectedItemResult;
        public GetCRMReportLstResult SelectedItemResult {
            get { return __SelectedItemResult; }
            set {
                if (__SelectedItemResult != value && value != null) {
                    Set(() => SelectedItemResult, ref __SelectedItemResult, value);
                    OnSelectedItemChanged(__SelectedItemResult);
                }


            }
        }

        private UcCompanyViewModel __ucCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get { return __ucCompanyVM; }
            set { Set(() => UcCompanyVM, ref __ucCompanyVM, value); }
        }

        private UcLevelSetViewModel __ucLevelSetVM;
        public UcLevelSetViewModel UcLevelSetVM {
            get { return __ucLevelSetVM; }
            set { Set(() => UcLevelSetVM, ref __ucLevelSetVM, value); }
        }



        private UcDateViewModel __ucRbtDateVM;
        public UcDateViewModel UcRbtDateVM {
            get { return __ucRbtDateVM; }
            set { Set(() => UcRbtDateVM, ref __ucRbtDateVM, value); }
        }

        private UcDateShiftViewModel __ucRbtDateShiftVM;
        public UcDateShiftViewModel UcRbtDateShiftVM {
            get { return __ucRbtDateShiftVM; }
            set { Set(() => UcRbtDateShiftVM, ref __ucRbtDateShiftVM, value); }
        }

        private UcDepositSearchViewModel __ucDepSearchVM;
        public UcDepositSearchViewModel UcDepSearchVM {
            get { return __ucDepSearchVM; }
            set { Set(() => UcDepSearchVM, ref __ucDepSearchVM, value); }
        }

        private UcIntRangeViewModel __ucIntRangeVM;
        public UcIntRangeViewModel UcIntRangeVM {
            get { return __ucIntRangeVM; }
            set { Set(() => UcIntRangeVM, ref __ucIntRangeVM, value); }
        }

        private UcCustomerIDViewModel __ucCustVM;
        public UcCustomerIDViewModel UcCustVM {
            get { return __ucCustVM; }
            set { Set(() => UcCustVM, ref __ucCustVM, value); }
        }

        private UcMthEndFxRateViewModel __ucMthEndFxRateVM;
        public UcMthEndFxRateViewModel UcMthEndFxRateVM {
            get { return __ucMthEndFxRateVM; }
            set { Set(() => UcMthEndFxRateVM, ref __ucMthEndFxRateVM, value); }
        }

        private UcAgentLabelListViewModel __ucAgentSummaryLabelVM;
        public UcAgentLabelListViewModel UcAgentSummaryLabelVM {
            get { return __ucAgentSummaryLabelVM; }
            set { Set(() => UcAgentSummaryLabelVM, ref __ucAgentSummaryLabelVM, value); }
        }


        private List<Option> __cbSource;
        public List<Option> CbSource {
            get { return __cbSource; }
            set { Set(() => CbSource, ref __cbSource, value); }
        }

        private string __SearchText;
        public string SearchText {
            get { return __SearchText; }
            set {
                Set(() => SearchText, ref __SearchText, value);
                OnSearchReportCommand(__SearchText);
            }
        }

        #region "bool use for Visibility"

        public bool IsShowTitle {
            get { return __isShowTitle; }
            set {
                Set(() => IsShowTitle, ref __isShowTitle, value);
            }
        }



        public bool IsToggleClicked {
            get { return __isToggleClicked; }
            set {
                Set(() => IsToggleClicked, ref __isToggleClicked, value);
            }
        }

        public bool IsShowTextBox {
            get { return __isShowTextBox; }
            set {
                Set(() => IsShowTextBox, ref __isShowTextBox, value);
            }
        }

        public bool IsShowDatePicker {
            get { return __isShowDatePicker; }
            set {
                Set(() => IsShowDatePicker, ref __isShowDatePicker, value);
            }
        }



        public bool IsShowListBox {
            get { return __isShowListBox; }
            set {
                Set(() => IsShowListBox, ref __isShowListBox, value);
            }
        }



        public bool IsShowMutiCheckList {
            get { return __isShowMutiCheckList; }
            set {
                Set(() => IsShowMutiCheckList, ref __isShowMutiCheckList, value);
            }
        }

        public bool IsShowCheckBox {
            get { return __isShowCheckBox; }
            set {
                Set(() => IsShowCheckBox, ref __isShowCheckBox, value);
            }
        }

        public bool IsShowUC_COMP {
            get { return __isShowUC_COMP; }
            set {
                Set(() => IsShowUC_COMP, ref __isShowUC_COMP, value);
            }
        }

        public bool IsShowUC_LEVELSET {
            get { return __isShowUC_LEVELSET; }
            set {
                Set(() => IsShowUC_LEVELSET, ref __isShowUC_LEVELSET, value);
            }
        }


        public bool IsShowUC_DATE_DR {
            get { return __isShowUC_DATE_DR; }
            set {
                Set(() => IsShowUC_DATE_DR, ref __isShowUC_DATE_DR, value);
            }
        }
        public bool IsShowUC_DATE {
            get { return __isShowUC_DATE; }
            set {
                Set(() => IsShowUC_DATE, ref __isShowUC_DATE, value);
            }
        }

        public bool IsShowUC_DEPSEARCH {
            get { return __isShowUC_DEPSEARCH; }
            set {
                Set(() => IsShowUC_DEPSEARCH, ref __isShowUC_DEPSEARCH, value);
            }
        }

        public bool IsShowRbtUC_DATE {
            get { return __isShowRbtUC_DATE; }
            set {
                Set(() => IsShowRbtUC_DATE, ref __isShowRbtUC_DATE, value);
            }
        }

        public bool IsShowRbtUC_DATE_S {
            get { return __isShowRbtUC_DATE_S; }
            set {
                Set(() => IsShowRbtUC_DATE_S, ref __isShowRbtUC_DATE_S, value);
            }
        }

        public bool IsShowUCIntRange {
            get { return __isShowUCIntRange; }
            set {
                Set(() => IsShowUCIntRange, ref __isShowUCIntRange, value);
            }
        }

        public bool IsShowUC_CUST {
            get { return __isShowUC_CUST; }
            set {
                Set(() => IsShowUC_CUST, ref __isShowUC_CUST, value);
            }
        }

        public bool IsShowUC_FXRATE {
            get { return __isShowUC_FXRATE; }
            set {
                Set(() => IsShowUC_FXRATE, ref __isShowUC_FXRATE, value);
            }
        }
        public bool IsShowUC_LABEL {
            get { return __isShowUC_LABEL; }
            set {
                Set(() => IsShowUC_LABEL, ref __isShowUC_LABEL, value);
            }
        }



        private bool _IsExpanded = true;
        public bool IsExpanded {
            get { return _IsExpanded; }
            set {
                // Set(() => IsExpanded, ref _IsExpanded, value);
                if (!string.IsNullOrEmpty(__SearchText)) {
                    __SearchText = "";
                    RaisePropertyChanged("SearchText");
                }

                SetExpended(false, value);
            }
        }
        #endregion "bool use for Visibility"

        #region "bool use for IsChecked"
        public bool IsCheckDATE_P {
            get { return __isCheckDATE_P; }
            set {
                Set(() => IsCheckDATE_P, ref __isCheckDATE_P, value);
                if (UcDateTimePeriodVM != null) UcDateTimePeriodVM.wIsEnabled = value;
            }
        }

        public bool IsCheckDATE_S {
            get { return __isCheckDATE_S; }
            set {
                Set(() => IsCheckDATE_S, ref __isCheckDATE_S, value);
                if (UcRbtDateShiftVM != null) UcRbtDateShiftVM.wIsEnabled = value;
            }
        }

        public bool IsCheckDATE {
            get { return __isCheckDATE; }
            set {
                Set(() => IsCheckDATE, ref __isCheckDATE, value);
                if (UcRbtDateVM != null) UcRbtDateVM.wIsEnabled = value;
            }
        }
        #endregion

        #endregion getters and setters

        #region private functions
        private void SetButtonExpendedProperty(bool? pIsExpended = null) {
            bool _isOnlySetButtonExpended = true;
            SetExpended(_isOnlySetButtonExpended);
        }

        private void SetExpended(bool pIsOnlySetButtonExpended = false, bool? pIsExpended = null) {

        }


        private void OnSelectedItemChanged(GetCRMReportLstResult pSelectedItem) {
            if (pSelectedItem != null) {
                ResetVisibility();
                //左邊菜單選擇的functionCode
                //FunctionCd = pSelectedItem.wFunctionCd;
                IsShowTitle = true;
                //Set_CommandEnable(CommandLst.PrintCommand, ConstantString.CHECKBOXVALUE_Y.Equals(pSelectedItem.wCanPrint));
                //Set_CommandEnable(CommandLst.ExportCommand, ConstantString.CHECKBOXVALUE_Y.Equals(pSelectedItem.wCanExport));
                //async 從db取得Data & 將Data加載頁面參數
                //LoadParamData(pSelectedItem.wFunctionCd);

                //用了幾個ListBox，將其它系統的Listbox Un Select(不同系統：轉碼系統，會計系統)
                UnSelectOtherListBox(pSelectedItem);
            } else {
                //剛打開Report，還沒選擇報表時，右邊清空.
                ResetVisibility();
                FunctionCd = "";
                Set_CommandEnable(CommandLst.PrintCommand, false);
                Set_CommandEnable(CommandLst.ExportCommand, false);
                ReportTitleName = Lang.statusPlsSelect + Lang.txtReport;
            }


        }
        /// <summary>
        ///用了幾個ListBox，將其它系統的Listbox Un Select(不同系統：轉碼系統，會計系統)
        /// </summary>
        /// <param name="pSelectedItem"></param>
        private void UnSelectOtherListBox(GetCRMReportLstResult pSelectedItem) {
            if (pSelectedItem != null && __lastSysGroup != pSelectedItem.SysGroup && __listBoxList.Count > 1) {
                foreach (var item in __listBoxList) {
                    if (item.SelectedItem != null && (item.Tag ?? "").ToString() != pSelectedItem.SysGroup) {
                        item.SelectedIndex = -1;
                    }
                }
                __lastSysGroup = pSelectedItem.SysGroup;

            }
        }

        private void OnGroupItemRightCommand() {
            IsToggleClicked = !IsToggleClicked;
        }

        private void OnScrollViewerLoadedCommand(object pObject) {
            if (pObject is ScrollViewer) {
                __scrollViewer = pObject as ScrollViewer;

            }
        }


        private void OnListBoxLoadedCommand(object pObject) {
            if (pObject is ListBox) {
                ListBox _item = pObject as ListBox;
                if (_item != null && !__listBoxList.Contains(_item)) {
                    __listBoxList.Add(_item);
                }

            }
        }

        private void OnSearchReportCommand(string pReportName) {
            __scrollViewer.ScrollToTop();
            __searchReportName = pReportName;


        }

        private void OnSelectReportCommand() {

        }

        private void OnResetReportCommand() {
            SearchText = "";
            OnSearchReportCommand(SearchText);
        }
        private string __searchReportName;
        private bool FilterResults(object obj) {
            //match items here with your TextBox value.. obj is an item from the list   
            __searchReportName = (__searchReportName ?? "").Trim();
            if (obj is GetCRMReportLstResult) {
                GetCRMReportLstResult _obj = obj as GetCRMReportLstResult;
                if (_obj == null) {
                    return true;
                }
                if (string.IsNullOrEmpty(__searchReportName)) {
                    _obj.IsExpanded = false;
                    return true;
                } else {
                    if (_obj.Title.ToUpper().Contains(__searchReportName.ToUpper())) {
                        _obj.IsExpanded = true;
                        return true;
                    }
                }

            }
            return false;
        }
        private void OnListBoxPreviewMouseWheelCommand(object e) {
            if (__scrollViewer != null && e is System.Windows.Input.MouseWheelEventArgs) {
                __scrollViewer.ScrollToVerticalOffset(__scrollViewer.VerticalOffset - (double)((System.Windows.Input.MouseWheelEventArgs)e).Delta);
            }


        }



        private List<Option> GetOptions(string pHasAllOption, string pSource) {
            List<Option> _lst = null;
            try {
                if (string.IsNullOrWhiteSpace(pSource))
                    return _lst;

                OptionLstBase _op = null;
                Assembly _assembly = Assembly.GetExecutingAssembly();
                Type _Type = _assembly.GetType(pSource);

                _op = (OptionLstBase)Activator.CreateInstance(_Type);

                if (_op != null) {
                    _lst = _op.Options;
                    if (pHasAllOption.Equals(ConstantString.CHECKBOXVALUE_Y))
                        _lst = _op.OptionsAll;
                }
            } catch (Exception) {
                _lst = null;
            }
            return _lst;
        }

        private Option SelectOption(IEnumerable<Option> options, string pSource) {
            string selectedOptionKey = null;
            try {
                Type type = Assembly.GetExecutingAssembly().GetType(pSource);

                object op = Activator.CreateInstance(type);

                if (op != null) {
                    var method = op.GetType().GetMethod("SelectOptionKey", BindingFlags.Instance | BindingFlags.IgnoreCase | BindingFlags.Public);
                    if (method != null)
                        selectedOptionKey = method.Invoke(op, null) as string;
                }
            } catch (Exception) {
                selectedOptionKey = null;
            }

            return options?.Any() == true ? options.FirstOrDefault(item => item.Key == selectedOptionKey) : null;
        }

        private string GetUrlParamters() {
            string _strExtend = String.Empty;
            try {
                if (__crtFunCd == "RIOUPENALTYSTARPT" || __crtFunCd == "rIOUPenaltyPreview" || __crtFunCd == "rSpecialIOUPenaltyPreview") {
                    string pShowSettleValue = "";
                    string pPenaltyType = "";
                    foreach (var item in this.paramList) {
                        if (item.wParamName == "pShowSettle={0}") {
                            InsertListBox _listBox = InsertListBoxs.FirstOrDefault(p => p.wParamName == item.wParamName);
                            pShowSettleValue = _listBox.wSelectOption.Key;
                        }
                        if (item.wParamName == "pPenaltyType={0}") {
                            InsertListBox _listBox = InsertListBoxs.FirstOrDefault(p => p.wParamName == item.wParamName);
                            pPenaltyType = _listBox.wSelectOption.Key;
                        }
                    }
                    if (pShowSettleValue == "P") {
                        __crtFunCd = pPenaltyType == "IOU" ? "rIOUPenaltyPreview" : "rSpecialIOUPenaltyPreview";
                    } else {
                        __crtFunCd = "RIOUPENALTYSTARPT";
                    }
                }

                _strExtend = string.Format("pReport={0}&pShift={1}&pCompMainNo={2}&pCompCName={3}&pLineGrp={4}&pLoginLocation={5}&pLoginLocName={6}&pLangCode={7}",
                    __crtFunCd, LoginInfo.wInputShift, LoginInfo.wCompMainNo, LoginInfo.wCompCName, LoginInfo.wLineGrp, LoginInfo.wLocation, LoginInfo.wLocationName, LoginInfo.wPrintoutLang);
                string _value = String.Empty;
                foreach (var item in this.paramList) {
                    ParamType _tmpType = Utils.ParseEnum<ParamType>(item.wParamType);
                    _value = string.Empty;
                    switch (Utils.ParseEnum<ParamType>(item.wParamType)) {
                        case ParamType.TEXTBOX:
                            InsertTextBox _texBox = InsertTextBoxs.FirstOrDefault(p => p.wParamName == item.wParamName);
                            if (_texBox != null) {
                                //if (_item.wIsNull.ToString().Equals(ConstantString.CHECKBOXVALUE_N) && string.IsNullOrWhiteSpace(_texBox.wTextBox))
                                //    throw new CustomException(DialogType.Error, string.Format("{0}: {1}", Utils.GetLangByKey(_texBox.wTextBlock), Lang.msgNeedValue));

                                if (!string.IsNullOrWhiteSpace(item.wInputValidation)) {
                                    Regex _rg = new Regex(item.wInputValidation);
                                    if (!string.IsNullOrWhiteSpace(_texBox.wTextBox) && !_rg.IsMatch(_texBox.wTextBox))
                                        throw new CustomException(DialogType.Error, string.Format("{0}: {1}", Utils.GetLangByKey(_texBox.wTextBlock), Lang.msgRegNotMath));
                                }
                                _value = string.Format(item.wParamName, _texBox.wTextBox);
                            }
                            break;
                        case ParamType.DATEPICKER:
                            InsertDatePicker _datePicker = InsertDatePickers.FirstOrDefault(p => p.wParamName == item.wParamName);
                            if (_datePicker != null) _value = string.Format(item.wParamName, _datePicker.wDate.ToString(ConstantString.STR_DATE));
                            break;
                        case ParamType.COMBOBOX:
                            InsertComboBox _comboBox = InsertComboBoxs.FirstOrDefault(p => p.wParamName == item.wParamName);
                            if (_comboBox != null && _comboBox.wSelectOption != null) _value = string.Format(item.wParamName, _comboBox.wSelectOption.Key);
                            break;
                        case ParamType.MCOMBOBOX:
                            InsertMComboBox _mComboBox = InsertMComboBoxs.FirstOrDefault(p => p.wParamName == item.wParamName);
                            if (_mComboBox != null && _mComboBox.wSelectOption != null) {
                                var nestOption = _mComboBox.wSelectOption as NestOption;
                                if (nestOption != null) {
                                    _value = string.Format(item.wParamName, nestOption.Key, nestOption.wSelectOption?.Key);
                                }
                            }
                            break;
                        case ParamType.AC_TEXTBOX:
                            InsertAutoCompleteTextBox _mAutoCompleteTextBox = InsertAutoCompleteTextBoxs.FirstOrDefault(p => p.wParamName == item.wParamName);
                            if (_mAutoCompleteTextBox != null && _mAutoCompleteTextBox.wSelectOption != null) {
                                var _option = _mAutoCompleteTextBox.wSelectOption as Option;
                                if (_option != null) {
                                    _value = string.Format(item.wParamName, _option.Key);
                                }
                            }
                            break;
                        case ParamType.LISTBOX:
                            InsertListBox _listBox = InsertListBoxs.FirstOrDefault(p => p.wParamName == item.wParamName);
                            if (_listBox != null && _listBox.wSelectOption != null) _value = string.Format(item.wParamName, _listBox.wSelectOption.Key);
                            break;
                        case ParamType.MLISTBOX:
                            InsertListBox _mutiListBox = InsertMutiListBoxs.FirstOrDefault(p => p.wParamName == item.wParamName);
                            string _selectedValue = "";
                            for (int i = 0; i < _mutiListBox.wListBoxOption.Count; i++) {
                                if (((RollsMary.Share.Models.Option)_mutiListBox.wListBoxOption[i]).IsSelected) {
                                    if (!string.IsNullOrEmpty(_selectedValue))
                                        _selectedValue += ",";
                                    _selectedValue += ((RollsMary.Share.Models.Option)_mutiListBox.wListBoxOption[i]).Key;
                                }
                            }
                            _value = string.Format(item.wParamName, _selectedValue);
                            break;
                        case ParamType.MCHECKLIST:
                            InsertListBox _mutiCheckList = InsertMutiListBoxs.FirstOrDefault(p => p.wParamName == item.wParamName);
                            string[] _listResult = new string[_mutiCheckList.wListBoxOption.Count];
                            for (int i = 0; i < _mutiCheckList.wListBoxOption.Count; i++) {
                                if (((RollsMary.Share.Models.Option)_mutiCheckList.wListBoxOption[i]).IsSelected)
                                    _listResult[i] = "Y";
                                else
                                    _listResult[i] = "N";
                            }
                            _value = string.Format(item.wParamName, _listResult);
                            break;
                        case ParamType.CHECKBOX:
                            InsertCheckBox _checkBox = InsertCheckBoxs.FirstOrDefault(p => p.wParamName == item.wParamName);
                            if (_checkBox != null) _value = string.Format(item.wParamName, _checkBox.wIsChecked ? ConstantString.CHECKBOXVALUE_Y : ConstantString.CHECKBOXVALUE_N);
                            break;
                        case ParamType.UC_COMP_L:
                        case ParamType.UC_COMP_D:
                        case ParamType.UC_DISTIC:
                            if (UcCompanyVM != null) {
                                string _location = String.Empty;
                                string _locationName = String.Empty;
                                string _locationGrp = String.Empty;
                                string _company = String.Empty;
                                string _currcode = string.Empty;
                                string _chipCode = string.Empty;
                                string _chiptype = string.Empty;
                                string _playtype = string.Empty;
                                string _custType = string.Empty;

                                if (UcCompanyVM.SelectedLocation != null) {
                                    _location = UcCompanyVM.SelectedLocation.wLocation;
                                    _locationName = UcCompanyVM.SelectedLocation.wTitle;
                                    _locationGrp = UcCompanyVM.SelectedLocation.wLocationGrp;
                                    //_currcode = UcCompanyVM.SelectedLocation.wCurrCode;
                                    _currcode = UcCompanyVM.wCurrCode;
                                    _chipCode = UcCompanyVM.wChipCode;
                                    _chiptype = UcCompanyVM.wChipType;
                                    _playtype = UcCompanyVM.wPlayType;
                                    _custType = UcCompanyVM.wDoubleIdentity;
                                }
                                if (_tmpType.Equals(ParamType.UC_COMP_L) && UcCompanyVM.MutilComp != null && UcCompanyVM.MutilComp.SelectedItems != null)
                                    _company = string.Join(",", UcCompanyVM.MutilComp.SelectedItems.ToList().Select(q => q.wCompNo).ToArray<int>());
                                if (_tmpType.Equals(ParamType.UC_COMP_D))
                                    _company = UcCompanyVM.wCompNo.ToString();
                                _value = string.Format(item.wParamName, _location, _locationName, _locationGrp, _company, _currcode, _chipCode, _chiptype, _playtype, _custType);
                            }
                            break;
                        case ParamType.UC_AGENT:
                            if (UcAgentCdVM != null) {
                                if (__crtFunCd != "RSPECIALMARKERRPT") {//報表-->營運借貸報表單獨處理
                                    if (item.wIsNull.ToString().Equals(ConstantString.CHECKBOXVALUE_N) && String.IsNullOrWhiteSpace(UcAgentCdVM.wAgentCode))
                                        throw new CustomException(DialogType.Error, Lang.msgRptNeedAgentCd);
                                }
                                _value = string.Format(item.wParamName, UcAgentCdVM.wAgentCodeIn, UcAgentCdVM.wAgentCode, UcAgentCdVM.wAgentCName, UcAgentCdVM.AgentData != null ? UcAgentCdVM.AgentData.wAgentCode : null);
                                if (!string.IsNullOrEmpty(UcAgentCdVM.wAgentCodeIn)) {
                                    __PageAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
                                }
                            }
                            break;
                        case ParamType.UC_AGENT_I:
                            if (UcAgentCd_I_VM != null) {
                                if (item.wIsNull.ToString().Equals(ConstantString.CHECKBOXVALUE_N) && String.IsNullOrWhiteSpace(UcAgentCd_I_VM.wAgentCode))
                                    throw new CustomException(DialogType.Error, Lang.msgRptNeedAgentCd_I);
                                _value = string.Format(item.wParamName, UcAgentCd_I_VM.wAgentCodeIn, UcAgentCd_I_VM.wAgentCode, UcAgentCd_I_VM.wAgentCName);
                            }
                            break;
                        case ParamType.UC_LVLSET:
                            if (UcLevelSetVM != null && UcLevelSetVM.SelectedLevelSet != null)
                                _value = string.Format(item.wParamName, UcLevelSetVM.SelectedLevelSet.wAgentLevel, UcLevelSetVM.wShowSubLevel, UcLevelSetVM.SelectedLevelSet.wCName);
                            break;
                        case ParamType.UC_DATE_DR:
                            InsertUcDateTimePeriodVM _InsertUcDateTime = InsertUcDateTimePeriodList.FirstOrDefault(p => p.wParamName == item.wParamName);
                            if (_InsertUcDateTime != null) {
                                UcDateTimePeriodVM = _InsertUcDateTime.UcDateTimePeriodVM;

                                if (UcDateTimePeriodVM.wToDateTime != null) {
                                    DateTime _toTime = (DateTime)UcDateTimePeriodVM.wToDateTime;
                                    _toTime = _toTime.AddDays(1).AddSeconds(-1);
                                    _value = string.Format(item.wParamName, Utils.DateTimeToString(UcDateTimePeriodVM.wFmDateTime), Utils.DateTimeToString(_toTime));
                                } else
                                    _value = string.Format(item.wParamName, Utils.DateTimeToString(UcDateTimePeriodVM.wFmDateTime), Utils.DateTimeToString(UcDateTimePeriodVM.wToDateTime));
                            }
                            break;
                        case ParamType.UC_INT_RA:
                            InsertUcIntRangeVM _InsertUcIntRange = InsertUcIntRangeList.FirstOrDefault(p => p.wParamName == item.wParamName);
                            if (_InsertUcIntRange != null) {
                                UcIntRangeVM = _InsertUcIntRange.UcIntRangeVM;
                                _value = string.Format(item.wParamName, UcIntRangeVM.wFmInt, UcIntRangeVM.wToInt);
                            }
                            break;
                        case ParamType.UC_DATE_P:
                        case ParamType.UC_DATE_PT:
                        case ParamType.UC_DATE_PD:
                            if (UcDateTimePeriodVM != null)
                                _value = string.Format(item.wParamName, Utils.DateTimeToString(UcDateTimePeriodVM.wFmDateTime), Utils.DateTimeToString(UcDateTimePeriodVM.wToDateTime));
                            //if (_tmpType.Equals(ParamType.UC_DATE_PT) || _tmpType.Equals(ParamType.UC_DATE_PD)) {
                            //    DateTime _toTime = UcDateTimePeriodVM.wToDateTime.GetValueOrDefault(DateTime.Now);
                            //    _toTime = _toTime.AddHours(_toTime.Hour * -1).AddMinutes(_toTime.Minute * -1).AddSeconds(_toTime.Second * -1);
                            //    _toTime = _toTime.AddHours(23).AddMinutes(59).AddSeconds(59);

                            //    _value = string.Format(item.wParamName, Utils.DateTimeToString(UcDateTimePeriodVM.wFmDateTime, ConstantString.STR_DATE), Utils.DateTimeToString(_toTime));

                            //}
                            break;
                        case ParamType.UC_DATE:
                            InsertDate _date = InsertDates.FirstOrDefault(p => p.wParamName == item.wParamName);
                            if (_date != null && _date.UcDateVM != null) _value = string.Format(item.wParamName, _date.UcDateVM.wYearMth);
                            break;
                        case ParamType.UC_DATE_R:
                        case ParamType.UC_DATE_RA:
                            string _shiftDateRbt = String.Empty;
                            string _shiftRbt = String.Empty;
                            string _fDateRbt = String.Empty;
                            string _tDateRbt = String.Empty;
                            string _yearMthRbt = String.Empty;
                            if (IsCheckDATE_S && UcRbtDateShiftVM != null) {
                                _shiftDateRbt = Utils.DateTimeToString(UcRbtDateShiftVM.wDate ?? DateTime.UtcNow.Date);
                                _shiftRbt = UcRbtDateShiftVM.wShift;
                            }
                            if (IsCheckDATE_P && UcDateTimePeriodVM != null) {
                                _fDateRbt = Utils.DateTimeToString(UcDateTimePeriodVM.wFmDateTime);
                                _tDateRbt = Utils.DateTimeToString(UcDateTimePeriodVM.wToDateTime);
                            }
                            if (IsCheckDATE && UcRbtDateVM != null) {
                                _yearMthRbt = UcRbtDateVM.wYearMth;
                            }
                            _value = string.Format(item.wParamName, _shiftDateRbt, _shiftRbt, _fDateRbt, _tDateRbt, _yearMthRbt);
                            break;
                        case ParamType.UC_DEPS_D:
                        case ParamType.UC_DEPS_V:
                            if (UcDepSearchVM != null) {
                                _value = string.Format(item.wParamName, UcDepSearchVM.wSearchType, UcDepSearchVM.wDayIssueInterest, UcDepSearchVM.wVoucherNo);
                            }
                            break;
                        case ParamType.UC_CUST:
                            if (UcCustVM != null) {
                                if (item.wIsNull.ToString().Equals(ConstantString.CHECKBOXVALUE_N) && String.IsNullOrWhiteSpace(UcCustVM.wCustomerCode))
                                    throw new CustomException(DialogType.Error, Lang.msgRptNeedCustomerName);
                                _value = string.Format(item.wParamName, UcCustVM.wCustomerID);
                            }
                            break;
                        case ParamType.UC_LABEL:
                        case ParamType.UC_LABEL_C:
                            if (UcAgentSummaryLabelVM != null) {
                                _value = string.Format(item.wParamName, string.Join(",", UcAgentSummaryLabelVM.Labels.SelectedItems.ToList().Select(q => q.Key).ToArray<string>()));
                            }
                            break;
                        case ParamType.UC_FXRATE:
                            if (UcMthEndFxRateVM != null) {
                                _value = string.Format(item.wParamName, UcMthEndFxRateVM.wYear + UcMthEndFxRateVM.wMonth, UcMthEndFxRateVM.wCurrCode);
                            }
                            break;
                        default:
                            break;
                    }
                    if (!string.IsNullOrWhiteSpace(_value))
                        _strExtend += @"&" + _value;
                }
                //報表-->營運借貸表 這個比較特殊，選擇下線的時候必須填戶口，這個單獨處理
                if (__crtFunCd == "RSPECIALMARKERRPT" && _strExtend.Contains("pShowSubLevel=Y") && UcAgentCdVM != null && String.IsNullOrWhiteSpace(UcAgentCdVM.wAgentCode)) {
                    throw new CustomException(DialogType.Error, Lang.msgRptNeedAgentCd);
                }

                if (__crtFunCd == "RREMITTANCERPT") {
                    _strExtend += @"&" + string.Format("pCompNo={0}", LoginInfo.wCompNo);
                }

                if (__crtFunCd == "CREDITISDIRECTACCEXPIRERPT") {
                    _strExtend += @"&" + string.Format("pYearMth={0}", LoginInfo.wYearMth);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Caution, ex.Message.ToString());
                return "";
            }
            return _strExtend;
        }

        #region "導出報表"
        private async void ExportExcelReport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            if (!string.IsNullOrEmpty(pParam)) {
                var response = new GetExcelReportRp();

                string taskKey = Variable.Get_IncrementTaskKey("Report");
                bool isNoData = false;
                try {
                    this.IsBusy = true;

                    var tokenRp = await this.repository.GetAccessToken(pParam);
                    if (tokenRp == null) return;

                    if (tokenRp.msg == "OK") {

                        SetTaskInProgress(true, "Excel", taskKey, Utils.GetLangByKey(this.GetReportTitleName(this.FunctionCd)), true, null, "", "", null);

                        response = await this.repository.GetExcelReport(tokenRp.bToken);
                        if (response.msg == "OK") {
                            if (response.pData == null || response.pData.Length == 0) {
                                isNoData = true;
                                throw new CustomException(Lang.global_msgNoRecord);
                            }
                            Open_Files(response.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                        } else {
                            isNoData = true;
                            ShowMessage(DialogType.Error, response.msg);
                        }
                    }
                } catch (CustomException _ce) {
                    isNoData = true;
                    ShowMessage(_ce.dialogType, _ce.Message);
                } catch (Exception ex) {
                    isNoData = true;
                    throw ex;
                } finally {
                    this.IsBusy = false;

                    bool _isShowMsg = (isNoData) ? false : true;
                    bool _isRemoveProgress = (isNoData) ? true : false;
                    SetTaskInProgress(false, "Excel", taskKey, Utils.GetLangByKey(this.GetReportTitleName(pFunctionCd)), true, new ModelBase() { bData = response.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.EXPORT }, "CRM.Report.dll", "CRM.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);
                }
            }
        }

        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            //if (!string.IsNullOrEmpty(pParam)) {
            //    ReportRepository _repository = new ReportRepository();
            //    GetActiveRptRp _grp = new GetActiveRptRp();
            //    string _taskKey = Variable.Get_IncrementTaskKey("Report");
            //    bool _isNoData = false;
            //    try {
            //        GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
            //        if (_rp == null) return;
            //        if (_rp.msg == ConstantString.STR_OK) {
            //            this.IsBusy = true;
            //            SetTaskInProgress(true, "Pdf", _taskKey, Utils.GetLangByKey("type" + pFunctionCd + "_Report"), true, null, "", "", null);
            //            _grp = await _repository.GetActiveReport(_rp.bToken);
            //            if (_grp.msg == "OK") {
            //                if (_grp.pData == null || _grp.pData.Length == 0) {
            //                    _isNoData = true;
            //                    throw new CustomException(Lang.global_msgNoRecord);
            //                }
            //                Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
            //            } else {
            //                _isNoData = true;
            //                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
            //            }
            //        } else {
            //            //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
            //        }
            //    } catch (CustomException _ce) {
            //        ShowMessage(_ce.dialogType, _ce.Message);
            //    } catch (Exception ex) {
            //        throw ex;
            //    } finally {
            //        this.IsBusy = false;
            //        bool _isShowMsg = (_isNoData) ? false : true;
            //        bool _isRemoveProgress = (_isNoData) ? true : false;
            //        SetTaskInProgress(false, "Pdf", _taskKey, Utils.GetLangByKey("type" + pFunctionCd + "_Report"), true, new ModelBase() { bData = _grp.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.PRINT }, "CRM.Report.dll", "CRM.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);


            //    }
            //}
        }

        #endregion "導出報表"
        #endregion private functions
    }
}