using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class AgentAppointDinnerViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentAppointDinnerViewModel>(TypeKey);
        }


        #region private properties
        private IMarketingRepository __repository;
        #endregion private properties

        private string selectedAgentCodeIn = "";

        public AgentAppointDinnerViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCAGENTAPPOINTDINNER;
            ModuleTitle = Lang.txtCreateAppointDinnerInfo;
            TitleName = Lang.txtCreateAppointDinnerInfo;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn.bAgentCodeIn != null) {
                //update
                UpdateMode = true;
                AllMDAgentList_MDD_V2Data = ParamIn.bData as ObservableCollection<GetMDAgentList_MDD_V2Result>;

                MDAgentList_MDD_V2Data = AllMDAgentList_MDD_V2Data.Where(a => a.wAgentCodeIn == ParamIn.bAgentCodeIn).FirstOrDefault();
                selectedAgentCodeIn = ParamIn.bAgentCodeIn;
                FormatDisplayData();

            } else{
                //insert
                UpdateMode = false;
                AllMDAgentList_MDD_V2Data = ParamIn.bData as ObservableCollection<GetMDAgentList_MDD_V2Result>;
                MDAgentList_MDD_V2Data = new GetMDAgentList_MDD_V2Result();
            }
            LoadData();
            base.Preload();
        }

        #region Command
        public override bool Before_SaveCommand() {
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            Save_Data();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            Del_Data();
            base.Run_DelCommand();
        }

        #endregion

        #region Data Binding

        private bool __UpdateMode = true;
        public bool UpdateMode {
            get { return __UpdateMode; }
            set {
                __UpdateMode = value;
                if (__UpdateMode) {
                    TitleName = Lang.txtChangeAppointDinnerInfo;
                    Set_CommandEnable(CommandLst.DelCommand, true);
                } else {
                    TitleName = Lang.txtCreateAppointDinnerInfo;
                    Set_CommandEnable(CommandLst.DelCommand, false);
                }
            }
        }

        //for reload data
        private ObservableCollection<GetMDAgentList_MDD_V2Result> __ALLMDAgentList_MDD_V2Data;
        public ObservableCollection<GetMDAgentList_MDD_V2Result> AllMDAgentList_MDD_V2Data {
            get { return __ALLMDAgentList_MDD_V2Data; }
            set {
                Set(() => AllMDAgentList_MDD_V2Data, ref __ALLMDAgentList_MDD_V2Data, value);
            }
        }

        //for display
        private GetMDAgentList_MDD_V2Result __MDAgentList_MDD_V2Data;
        public GetMDAgentList_MDD_V2Result MDAgentList_MDD_V2Data {
            get { return __MDAgentList_MDD_V2Data; }
            set {
                Set(() => MDAgentList_MDD_V2Data, ref __MDAgentList_MDD_V2Data, value);
            }
        }

        //for display
        private GetSpecifyDinnerResult __SpecifyDinnerData;
        public GetSpecifyDinnerResult SpecifyDinnerData {
            get { return __SpecifyDinnerData; }
            set {
                Set(() => SpecifyDinnerData, ref __SpecifyDinnerData, value);
                RaisePropertyChanged("SpecifyDinnerData");
            }
        }

        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel();
                    _UcAgentVM.isVisNickName = System.Windows.Visibility.Visible;
                    _UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                    //   if(SpecifyDinnerData != null)
                    // _UcAgentListVM.wAgentList_Text = SpecifyDinnerData.wAgentCodeIn;
                }
                return _UcAgentVM;
            }
        }

        #endregion

        #region Function

        private async void LoadData(string pAgentCodeIn = "") {
            IsBusy = true;
            try {
                GetSpecifyDinnerRt _rt = null;
                GetSpecifyDinnerRp _u = null;
                if (UpdateMode) {
                     _rt = new GetSpecifyDinnerRt() {
                        pAgentCodeIn = MDAgentList_MDD_V2Data.wAgentCodeIn
                    };
                     _u = await __repository.GetSpecifyDinnerAsync(_rt);

                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {
                            //update
                            SpecifyDinnerData = _u.wLst.FirstOrDefault();

                            SetAgentVMAgentCode(SpecifyDinnerData.wAgentCodeIn);
                        } else {
                            SpecifyDinnerData = new GetSpecifyDinnerResult();
                            SetAgentVMAgentCode(selectedAgentCodeIn);
                            UpdateMode = false;
                            //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                         SpecifyDinnerData = new GetSpecifyDinnerResult();
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }
                } else {
                    //insert data mode
                    //if (!string.IsNullOrEmpty(pAgentCodeIn)) {
                    //    _rt = new GetSpecifyDinnerRt() {
                    //        pAgentCodeIn = pAgentCodeIn
                    //    };
                    //    _u = await __repository.GetSpecifyDinnerAsync(_rt);

                    //    if (_u.msg == "OK") {
                    //        if (_u.wRecordCount > 0) {
                    //            SpecifyDinnerData = _u.wLst.FirstOrDefault();
                    //        }
                    //    }
                    //    MDAgentList_MDD_V2Data = AllMDAgentList_MDD_V2Data.Where(a => a.wAgentCodeIn == pAgentCodeIn).FirstOrDefault();


                    //} else

                    SpecifyDinnerData = new GetSpecifyDinnerResult();
                    MDAgentList_MDD_V2Data = AllMDAgentList_MDD_V2Data.Where(a => a.wAgentCodeIn == pAgentCodeIn).FirstOrDefault();
                }
                if(MDAgentList_MDD_V2Data != null)
                    FormatDisplayData();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void Save_Data() {
            try {
               IsBusy = true;
                List<GetSpecifyDinnerResult> UpdateData = new List<GetSpecifyDinnerResult>();
                if (UpdateMode) {
                    SpecifyDinnerData.wUpdBy = UpdateUserRid ?? 0;
                    SpecifyDinnerData.wUpdDt = DateTime.Now;
                    SpecifyDinnerData.RecordState = 'U';

                    UpdateData.Add(SpecifyDinnerData);
                } else {
                    //insert data mode
                    GetSpecifyDinnerResult data = new GetSpecifyDinnerResult() {
                        wAgentCodeIn = MDAgentList_MDD_V2Data.wAgentCodeIn,
                        wTheme = SpecifyDinnerData.wTheme,
                        wRemark = SpecifyDinnerData.wRemark,
                        wStatus = 'O',
                        wCurDateTime = DateTime.Now,
                        wUpdBy = UpdateUserRid ?? 0,
                        wUpdDt = DateTime.Now,
                       RecordState = 'I'
                };
                    UpdateData.Add(data);
                }

                SetSpecifyDinnerRp _u = __repository.SetSpecifyDinner(new SetSpecifyDinnerRt() { bMainCompNo = LoginInfo.wCompMainNo, pData = UpdateData.ToArray() });

                if (_u.msg == "OK") {
                    // UpdateMode = true;
                    //LoadData();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void Del_Data() {
            try {
                IsBusy = true;
                List<GetSpecifyDinnerResult> UpdateData = new List<GetSpecifyDinnerResult>();
                SpecifyDinnerData.wUpdBy = UpdateUserRid ?? 0;
                SpecifyDinnerData.wUpdDt = DateTime.Now;
                SpecifyDinnerData.RecordState = 'D';

                UpdateData.Add(SpecifyDinnerData);

                SetSpecifyDinnerRp _u = __repository.SetSpecifyDinner(new SetSpecifyDinnerRt() { bMainCompNo = LoginInfo.wCompMainNo, pData = UpdateData.ToArray() });

                if (_u.msg == "OK") {
                    // UpdateMode = true;
                    //LoadData();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                if (sender != null) {
                     if(AllMDAgentList_MDD_V2Data.Where(a=>a.wAgentCodeIn == _UcAgentVM.wAgentCodeIn).Count() > 0) {
                        if (MDAgentList_MDD_V2Data == null) MDAgentList_MDD_V2Data = new GetMDAgentList_MDD_V2Result();
                        MDAgentList_MDD_V2Data.wAgentCodeIn = _UcAgentVM.wAgentCodeIn;
                        MDAgentList_MDD_V2Data.wAgentCode_Display = _UcAgentVM.wAgentCode;
                        MDAgentList_MDD_V2Data.wCName = _UcAgentVM.wAgentCName;
                        MDAgentList_MDD_V2Data.wNickName = _UcAgentVM.wAgentNickName;

                        Set_CommandEnable(CommandLst.SaveCommand,true);
                        LoadData(_UcAgentVM.wAgentCodeIn);
                    }
                     else {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                        ShowMessage(DialogType.Error, Lang.txt_msgAgentNotInList);
                    }
                }
            }
        }

        private void SetAgentVMAgentCode (string pAgentCodeIn) {
            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                UcAgentVM.wAgentCodeIn = pAgentCodeIn;
                RaisePropertyChanged("UcAgentVM");
            }

        }

        private void FormatDisplayData() {
            MDAgentList_MDD_V2Data.wAgentType_Display = MDAgentList_MDD_V2Data.wAgentType;
            if (!string.IsNullOrEmpty(MDAgentList_MDD_V2Data.wLang1)) MDAgentList_MDD_V2Data.wLang1_Display = LangOpLst.Options.Where(a => a.Key == MDAgentList_MDD_V2Data.wLang1).Select(a => a.Title).FirstOrDefault(); ;
            MDAgentList_MDD_V2Data.wSex1_Display = SexOptLst.Options.Where(a => a.Key == MDAgentList_MDD_V2Data.wSex.ToString()).Select(a => a.Title).FirstOrDefault();
            MDAgentList_MDD_V2Data.wInOutPeriod_Display = MDAgentList_MDD_V2Data.wInOutPeriod + Lang.txtday;

        }


        #endregion


    }
}

