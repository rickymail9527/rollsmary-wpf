using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;

namespace RollsMary.Base.ViewModel {

    public class SearchPanelV2ControlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SearchPanelV2ViewModel>(TypeKey);
        }

        public SearchPanelV2ControlViewModel() { }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "SEARCHPANEL";
            ModuleTitle = "Search Panel";
        }

        public GetFunctionSearchPanelResult ControlData;

        private string __ControlType = "";
        public string ControlType { get { return __ControlType; } set { Set(() => ControlType, ref __ControlType, value); SetControl(value); } }

        private string __ControlText = "";
        public string ControlText { get { return __ControlText; } set { Set(() => ControlText, ref __ControlText, value); } }




        //Value------------------------------------------------------------------------
        private string __ValueCondition = "EQUAL";
        public string ValueCondition { get { return __ValueCondition; } set { Set(() => ValueCondition, ref __ValueCondition, value); } }

        private string __ValueText = "";
        public string ValueText { get { return __ValueText; } set { Set(() => ValueText, ref __ValueText, value); } }


        private int? __ValueInt;
        public int? ValueInt { get { return __ValueInt; } set { Set(() => ValueInt, ref __ValueInt, value); } }


        private int? __ValueInt_TO;
        public int? ValueInt_TO { get { return __ValueInt_TO; } set { Set(() => ValueInt_TO, ref __ValueInt_TO, value); } }


        private UserControls.UcDateViewModel __UcDateVM;
        public UserControls.UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (__UcDateVM == null && VisDate) {
                    __UcDateVM = new UserControls.UcDateViewModel();
                }
                return __UcDateVM;
            }
        }


        private UserControls.UcDateViewModel __UcDateVM_TO;
        public UserControls.UcDateViewModel UcDateVM_TO {
            get {
                //Load when using control
                if (__UcDateVM_TO == null && VisDate_Range) {
                    __UcDateVM_TO = new UserControls.UcDateViewModel();
                }
                return __UcDateVM_TO;
            }
        }

        private UserControls.UcAgentViewModel __UcAgentVM;
        public UserControls.UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (__UcAgentVM == null && VisUC_Agent) {
                    __UcAgentVM = new UserControls.UcAgentViewModel();
                }
                return __UcAgentVM;
            }
        }

        private UserControls.UcListViewModel __UcListVM;
        public UserControls.UcListViewModel UcListVM {
            get {
                //Load when using control
                if (__UcListVM == null && VisList) {
                    __UcListVM = new UserControls.UcListViewModel() { IsShowText = false };


                    switch (ControlData.wType) {
                        case "LIST_S":
                        case "LIST_M":
                            __UcListVM.ShowType = UcListShowType.ListBox;
                            break;
                        case "LIST_CB":
                            __UcListVM.ShowType = UcListShowType.CheckBox;
                            break;
                        case "LIST_CL":
                            __UcListVM.ShowType = UcListShowType.CheckList;
                            break;
                        default:
                            __UcListVM.ShowType = UcListShowType.ComboBox;
                            break;
                    }

                    __UcListVM.ItemList = new List<Share.Models.Option>();
                }
                return __UcListVM;
            }
        }

        //Visibility------------------------------------------------------------------------
        private bool __VisCondition = true;
        public bool VisCondition { get { return __VisCondition; } set { Set(() => VisCondition, ref __VisCondition, value); } }


        private bool __VisText = false;
        public bool VisText { get { return __VisText; } set { Set(() => VisText, ref __VisText, value); } }

        private bool __VisList = false;
        public bool VisList { get { return __VisList; } set { Set(() => VisList, ref __VisList, value); } }

        private bool __VisDate = false;
        public bool VisDate { get { return __VisDate; } set { Set(() => VisDate, ref __VisDate, value); } }

        private bool __VisDate_Range = false;
        public bool VisDate_Range { get { return __VisDate_Range; } set { Set(() => VisDate_Range, ref __VisDate_Range, value); } }

        private bool __VisYear = false;
        public bool VisYear { get { return __VisYear; } set { Set(() => VisYear, ref __VisYear, value); } }

        private bool __VisNum = false;
        public bool VisNum { get { return __VisNum; } set { Set(() => VisNum, ref __VisNum, value); } }

        private bool __VisNum_Range = false;
        public bool VisNum_Range { get { return __VisNum_Range; } set { Set(() => VisNum_Range, ref __VisNum_Range, value); } }

        private bool __VisTenk = false;
        public bool VisTenk { get { return __VisTenk; } set { Set(() => VisTenk, ref __VisTenk, value); } }

        private bool __VisTenk_Range = false;
        public bool VisTenk_Range { get { return __VisTenk_Range; } set { Set(() => VisTenk_Range, ref __VisTenk_Range, value); } }


        private bool __VisUC_Agent = false;
        public bool VisUC_Agent { get { return __VisUC_Agent; } set { Set(() => VisUC_Agent, ref __VisUC_Agent, value); } }

        //Function------------------------------------------------------------------------
        private void SetControl(string pControlType) {
            switch (pControlType) {
                case "TEXT":
                    VisText = true;
                    break;
                case "COMBOBOX":
                case "LIST_CB":
                case "LIST_CL":
                case "LIST_S":
                case "LIST_M":
                    VisList = true;


                    string[] _optionLstParams = ControlData.wListOpt.Split(';');
                    Type _type = Type.GetType(_optionLstParams[0] + "," + Assembly.LoadFrom(AppDomain.CurrentDomain.BaseDirectory + "RollsMary.Share.dll"));
                    object _o = Activator.CreateInstance(_type);

                    PropertyInfo propInfo = _type.GetProperty(_optionLstParams[1]);

                    List<Option> _l = (List<Option>)propInfo.GetValue(_o);

                    foreach (var item in _l) {
                        UcListVM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }

                    if (new string[] { "LIST_CB", "LIST_M" }.Contains(pControlType)) {
                        UcListVM.SelectionMode = System.Windows.Controls.SelectionMode.Multiple;
                    } else if (UcListVM.ItemList.Count > 0) {
                        Option _select = null;
                        if (!string.IsNullOrEmpty(ValueText)) {
                            _select = UcListVM.ItemList.Where(s => s.Key.ToUpper().Equals(ValueText.ToUpper())).FirstOrDefault();
                        }
                        if (_select == null) {
                            _select = UcListVM.ItemList[0];
                        }
                        UcListVM.SelectedItem = _select;
                    }

                    _l = null;
                    _o = null;

                    break;
                case "DATE":
                    VisDate = true;
                    UcDateVM.IsShowDate = true;
                    UcDateVM.IsShowDateText = false;

                    if (!string.IsNullOrEmpty(ValueText) && ValueText == "NOW") {
                        UcDateVM.wDate = DateTime.Now;
                    }
                    break;
                case "DATE_RANGE":
                    VisDate = true;
                    VisDate_Range = true;
                    VisCondition = false;

                    UcDateVM.IsShowDate = true;
                    UcDateVM.IsShowDateText = false;
                    UcDateVM_TO.IsShowDate = true;
                    UcDateVM_TO.IsShowDateText = false;
                    break;
                case "DATETIME":
                    VisDate = true;
                    UcDateVM.IsShowDate = true;
                    UcDateVM.IsShowDateText = false;
                    UcDateVM.IsShowTime = true;
                    if (!string.IsNullOrEmpty(ValueText) && ValueText == "NOW") {
                        UcDateVM.wDate = DateTime.Now;
                        UcDateVM.wTime = DateTime.Now;
                    }
                    break;
                case "DATETIME_RANGE":
                    VisDate = true;
                    VisDate_Range = true;
                    VisCondition = false;

                    UcDateVM.IsShowDate = true;
                    UcDateVM.IsShowDateText = false;
                    UcDateVM.IsShowTime = true;
                    UcDateVM_TO.IsShowDate = true;
                    UcDateVM_TO.IsShowDateText = false;
                    UcDateVM_TO.IsShowTime = true;
                    break;
                case "YEAR":
                    VisDate = true;
                    UcDateVM.IsShowYear = true;
                    UcDateVM.IsShowYearText = false;
                    break;
                case "YEARMTH":
                    VisDate = true;
                    UcDateVM.IsShowYearMth = true;
                    UcDateVM.IsShowYearMthText = false;
                    if (!string.IsNullOrEmpty(ValueText)) {
                        UcDateVM.wYearMth = ValueText;
                    }

                    break;
                case "NUM":
                    VisNum = true;
                    break;
                case "NUM_RANGE":
                    VisNum = true;
                    VisNum_Range = true;
                    break;
                case "NUM10K":
                    VisNum = true;
                    VisTenk = true;
                    break;
                case "NUM10K_RANGE":
                    VisNum = true;
                    VisTenk = true;

                    VisNum_Range = true;
                    VisTenk_Range = true;
                    break;
                case "UC_AGENT":
                    VisUC_Agent = true;

                    UcAgentVM.VisAgentCodeText = System.Windows.Visibility.Collapsed;
                    break;

                default:
                    break;
            }
        }

        //------------------------------------------------------------------------

    }
}