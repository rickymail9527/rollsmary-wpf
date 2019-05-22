using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;

using ToolsBox.Service;
using ToolsBox.SMSService;
using ToolsBox.Util;

using System.Collections.ObjectModel;
using System.Collections.Generic;
using System.Windows.Media;
using System.Windows.Controls;
using System;
using System.Data;
using System.Linq;
using System.Dynamic;

using SMSEngine.Models;
using SMSEngine;

using ToolsBox.Util;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models.SMS;
using RollsMary.Share;

using ToolsBox.Util.Data;

namespace ToolsBox.ViewModel {
    public class MainViewModel : ViewModelBase {
        #region private properties
        private readonly ISMSRepository __repository;
        private SMSEbola __SMSEbola = new SMSEbola();
        #endregion private properties

        #region requests
        #endregion requests

        //Constructor
        public MainViewModel(ISMSRepository pRepository) {
            __repository = pRepository;
        }

        #region commands
        private RelayCommand __SMSProcessStepsCommand;

        public RelayCommand SMSProcessStepsCommand {
            get {
                if (__SMSProcessStepsCommand == null)
                    __SMSProcessStepsCommand = new RelayCommand(OnSMSProcessStepsCommand);
                return __SMSProcessStepsCommand;
            }
        }

        //private RelayCommand<object> __mouseWheelScaleCommand;

        //public RelayCommand<object> MouseWheelScaleCommand {
        //    get {
        //        if (__mouseWheelScaleCommand == null)
        //            __mouseWheelScaleCommand = new RelayCommand<object>(OnMouseWheelScaleCommand);
        //        return __mouseWheelScaleCommand;
        //    }
        //}


        #endregion commands

        #region getters and setters
        SMSEngineCore __SMSEngine = null;
        public SMSEngineCore SMSEngineCore {
            get {
                if (__SMSEngine == null)
                    __SMSEngine = new SMSEngineCore();
                return __SMSEngine;
            }

            private set {
                __SMSEngine = value;
            }
        }

        private ObservableCollection<Model.SMSProcessStepsModel> __SMSModelList = new ObservableCollection<Model.SMSProcessStepsModel>();
        public ObservableCollection<Model.SMSProcessStepsModel> SMSModelList {
            get {
                return __SMSModelList;
            }
            set {
                Set(() => SMSModelList, ref __SMSModelList, value);
            }
        }

        private double __scaleValue = 1;
        public double ScaleValue {
            get { return __scaleValue; }
            set { __scaleValue = value; }
        }

        private string __templateType = "";
        public string TemplateType {
            get { return __templateType; }
            set { Set(() => TemplateType, ref __templateType, value); }
        }

        public string __recipientType = "";
        public string RecipientType {
            get { return __recipientType; }
            set { Set(() => RecipientType, ref __recipientType, value); }
        }

        public string __langType = "zh-TW";
        public string LangType {
            get { return __langType; }
            set { Set(() => LangType, ref __langType, value); }
        }

        public string __dataSourceName = "design.CustWinLoss";
        public string DataSourceName {
            get { return __dataSourceName; }
            set {
                Set(() => DataSourceName, ref __dataSourceName, value);
                DataSourceAlias = value;
            }
        }

        public string __dataSourceAlias = "CustWinLoss";
        public string DataSourceAlias {
            get { return __dataSourceAlias; }
            set { Set(() => DataSourceAlias, ref __dataSourceAlias, value); }
        }

        public string __dataSourceName2 = "";
        public string DataSourceName2 {
            get { return __dataSourceName2; }
            set {
                Set(() => DataSourceName2, ref __dataSourceName2, value);
                DataSourceAlias2 = value;
            }
        }

        public string __dataSourceAlias2 = "";
        public string DataSourceAlias2 {
            get { return __dataSourceAlias2; }
            set { Set(() => DataSourceAlias2, ref __dataSourceAlias2, value); }
        }

        public string __SPName = "GetSMSCustWinLoss";
        public string SPName {
            get { return __SPName; }
            set {
                Set(() => SPName, ref __SPName, value);
                __SPName = value;
            }
        }

        public long __SPRowID = 1000137134;
        public long SPRowID {
            get { return __SPRowID; }
            set {
                Set(() => SPRowID, ref __SPRowID, value);
                __SPRowID = value;
            }
        }

        public string __SPAlias = "SMSWinLoss";
        public string SPAlias {
            get { return __SPAlias; }
            set { Set(() => SPAlias, ref __SPAlias, value); }
        }

        private ObservableCollection<GetSMSLvl1TemplateResult> __lvl1Template = new ObservableCollection<GetSMSLvl1TemplateResult>();
        public ObservableCollection<GetSMSLvl1TemplateResult> Lvl1Template {
            get { return __lvl1Template; }
            set { Set(() => Lvl1Template, ref __lvl1Template, value); }
        }

        private ObservableCollection<GetSMSLvl2TemplateResult> __lvl2Template = new ObservableCollection<GetSMSLvl2TemplateResult>();
        public ObservableCollection<GetSMSLvl2TemplateResult> Lvl2Template {
            get { return __lvl2Template; }
            set { Set(() => Lvl2Template, ref __lvl2Template, value); }
        }

        private ObservableCollection<GetSMSLvl3TemplateResult> __lvl3Template = new ObservableCollection<GetSMSLvl3TemplateResult>();
        public ObservableCollection<GetSMSLvl3TemplateResult> Lvl3Template {
            get { return __lvl3Template; }
            set { Set(() => Lvl3Template, ref __lvl3Template, value); }
        }
        #endregion

        #region public functions
        #endregion public functions

        #region private functions
        private async void ProcessSMS() {
            __SMSEbola = new SMSEbola() {
                Lang = "zh-TW",
                TemplateType = (TemplateType)Enum.Parse(typeof(TemplateType), TemplateType),
                RecipientType = (RecipientType)Enum.Parse(typeof(RecipientType), RecipientType)
            };

            Lvl1Template = new ObservableCollection<GetSMSLvl1TemplateResult>();
            Lvl2Template = new ObservableCollection<GetSMSLvl2TemplateResult>();
            Lvl3Template = new ObservableCollection<GetSMSLvl3TemplateResult>();

            List<SMSStage1Model> _Lvl1List = new List<SMSStage1Model>();
            List<SMSStage2Model> _Lvl2List = new List<SMSStage2Model>();
            List<SMSStage3Model> _Lvl3List = new List<SMSStage3Model>();

            GetSMSLvl1TemplateRp _lvl1Rp = await __repository.GetSMSLvl1Template(TemplateType, (int)(RecipientType)Enum.Parse(typeof(RecipientType), RecipientType), LangType, 9999, 1);
            if (_lvl1Rp != null) {
                if (_lvl1Rp.wLst != null) {
                    Lvl1Template = new ObservableCollection<GetSMSLvl1TemplateResult>(_lvl1Rp.wLst);

                    foreach (GetSMSLvl1TemplateResult _r1 in _lvl1Rp.wLst) {
                        _Lvl1List.Add(_r1.CastWithPropertyNames<SMSStage1Model>());
                    }
                }
            }

            GetSMSLvl2TemplateRp _lvl2Rp = await __repository.GetSMSLvl2Template(TemplateType, (int)(RecipientType)Enum.Parse(typeof(RecipientType), RecipientType), LangType, 9999, 1);
            if (_lvl2Rp != null) {
                if (_lvl2Rp.wLst != null) {
                    Lvl2Template = new ObservableCollection<GetSMSLvl2TemplateResult>(_lvl2Rp.wLst);

                    foreach (GetSMSLvl2TemplateResult _r2 in _lvl2Rp.wLst) {
                        _Lvl2List.Add(_r2.CastWithPropertyNames<SMSStage2Model>());
                    }
                }
            }

            GetSMSLvl3TemplateRp _lvl3Rp = await __repository.GetSMSLvl3Template(TemplateType, (int)(RecipientType)Enum.Parse(typeof(RecipientType), RecipientType), LangType, 9999, 1);
            if (_lvl3Rp != null) {
                if (_lvl3Rp.wLst != null) {
                    Lvl3Template = new ObservableCollection<GetSMSLvl3TemplateResult>(_lvl3Rp.wLst);

                    foreach (GetSMSLvl3TemplateResult _r3 in _lvl3Rp.wLst) {
                        _Lvl3List.Add(_r3.CastWithPropertyNames<SMSStage3Model>());
                    }
                }
            }

            _lvl3Rp = await __repository.GetSMSLvl3Template("", (int)SMSEngine.Models.RecipientType.GLOBAL, LangType, 9999, 1);
            if (_lvl3Rp != null) {
                if (_lvl3Rp.wLst != null) {
                    Lvl3Template = new ObservableCollection<GetSMSLvl3TemplateResult>(_lvl3Rp.wLst);

                    foreach (GetSMSLvl3TemplateResult _r3 in _lvl3Rp.wLst) {
                        _Lvl3List.Add(_r3.CastWithPropertyNames<SMSStage3Model>());
                    }
                }
            }

            SMSEngineCore.SetRules(_Lvl1List, _Lvl2List, _Lvl3List);

            Dictionary<string, object> _dataSourceList = new Dictionary<string, object>();
            _dataSourceList[DataSourceAlias] = DataSourceName;
            _dataSourceList[DataSourceAlias2] = DataSourceName2;

            dynamic _spObj = new ExpandoObject();

            _spObj.wName = SPName;
            _spObj.wRowID = SPRowID;

            _dataSourceList[SPAlias] = _spObj;

            foreach (string _key in _dataSourceList.Keys) {
                GetDataTableRp _dRp = null;
                
                if(_dataSourceList[_key] is string)
                    _dRp = await __repository.GetLastRowDataWithName(_dataSourceList[_key] as string);
                else {
                    _dRp = await __repository.GetDataWithStoredProcedure((_dataSourceList[_key] as dynamic).wName, (_dataSourceList[_key] as dynamic).wRowID);
                }

                if (_dRp != null && _dRp.wData != null) {
                    //Type _type = Util.Func.GetTableType(_d1Rp.wData);

                    //Need to change following Model naming
                    if (_key == "Rolling") {
                        RollingModel _data = _dRp.wData.DataTableToList<RollingModel>().FirstOrDefault();

                        if (_data != null)
                            __SMSEbola.Data.Add(_key, _data);
                    }
                    else if (_key == "SMSWinLoss") {
                        List<SMSWinLossModel> _dataList = _dRp.wData.DataTableToList<SMSWinLossModel>();
                        SMSWinLossModel _dataHeader = _dataList.FirstOrDefault();
                        SMSWinLossModel _dataLatest = _dataList.OrderBy(o => o.wUpdDt).FirstOrDefault();

                        _dataHeader.wLang = "zh-TW";
                        _dataHeader.wCompName = "星際";
                        _dataHeader.wCount = _dataList.Count();
                        _dataHeader.wDataList = _dataList;
                        _dataHeader.wLatestStatus = _dataLatest.wStatus;

                        if (_dataList != null) {
                            __SMSEbola.Data.Add("WinLossHeader", _dataHeader);
                            __SMSEbola.Data.Add("WinLossLatest", _dataLatest);
                        }
                    }
                    else if (_key == "vwCustomer") {
                        CustomerModel _data = _dRp.wData.DataTableToList<CustomerModel>().FirstOrDefault();

                        if (_data != null)
                            __SMSEbola.Data.Add(_key, _data);
                    }
                    else if (_key == "CustWinLoss" || _key == "vwCustWinLossTranDisplay") {
                        CustWinLossModel _data = _dRp.wData.DataTableToList<CustWinLossModel>().FirstOrDefault();

                        if (_data != null)
                            __SMSEbola.Data.Add(_key, _data);
                    }
                    else if (_key == "vwAgent") {
                        AgentModel _data = _dRp.wData.DataTableToList<AgentModel>().FirstOrDefault();

                        if (_data != null)
                            __SMSEbola.Data.Add(_key, _data);
                    }
                }
            }

            List<SMSEbola> _SMSList = new List<SMSEbola>();

            __SMSEbola = SMSEngineCore.SMSEngineProcess(
                __SMSEbola
                , _SMSList);


            List<Model.SMSProcessStepsModel> _SMSProcessStepsModelList = new List<Model.SMSProcessStepsModel>();

            int _idx = 0;
            foreach (SMSEbola _e in _SMSList) {
                if (_e != null && _e.DebugStageList != null && _e.DebugStageList.Count() > 0) {
                    if (_idx < _e.DebugStageList.Count()) {
                        Model.SMSProcessStepsModel _smsPSModel = _e.DebugStageList[_idx].CastWithPropertyNames<Model.SMSProcessStepsModel>();

                        if (_idx == 0) {
                            if (_e.l1 != null) {
                                _smsPSModel.TemplateInvolved = "Lvl1: " + _e.l1.wTemplateValue ?? "";
                                _smsPSModel.BackgroundColor = new SolidColorBrush(new Color { A = 0xFF, R = 0xDD, G = 0xDD, B = 0xFF });
                            }
                        }
                        else if (_idx == _e.DebugStageList.Count() - 2) {
                            if (_e.Data.ContainsKey("l3")) {
                                string _preFix = "";
                                List<SMSStage3Model> _lvl3List = _e.Data["l3"] as List<SMSStage3Model>;

                                foreach (SMSStage3Model _lvl3 in _lvl3List) {
                                    _smsPSModel.TemplateInvolved = _smsPSModel.TemplateInvolved + _preFix + "Lvl3: " + _lvl3.wTemplateName;
                                    _preFix = "\n";
                                    _smsPSModel.BackgroundColor = new SolidColorBrush(new Color { A = 0xFF, R = 0xDD, G = 0xFF, B = 0xDD });
                                }
                            }
                        }
                        else if (_idx == _e.DebugStageList.Count() - 1) {
                            _smsPSModel.TemplateInvolved = "Result: " + _e.L4SmsResult ?? "";
                            _smsPSModel.BackgroundColor = new SolidColorBrush(new Color { A = 0xFF, R = 0xDD, G = 0xFF, B = 0xDD });
                        }
                        else {
                            if (_e.l2List != null) {
                                string _preFix = "";
                                foreach (SMSStage2Model _lvl2 in _e.l2List) {
                                    _smsPSModel.TemplateInvolved = _smsPSModel.TemplateInvolved + _preFix + "Lvl2: " + _lvl2.wTemplateName;
                                    _preFix = "\n";
                                    _smsPSModel.BackgroundColor = new SolidColorBrush(new Color { A = 0xFF, R = 0xFF, G = 0xFF, B = 0xDD });
                                }
                            }
                        }


                        _SMSProcessStepsModelList.Add(_smsPSModel);
                        _idx++;
                    }
                }
            }

            SMSModelList = new ObservableCollection<Model.SMSProcessStepsModel>(_SMSProcessStepsModelList);
            //StepDisplay(sms);
        }

        private void OnSMSProcessStepsCommand() {
            if (String.IsNullOrEmpty(TemplateType) || String.IsNullOrEmpty(RecipientType) || String.IsNullOrEmpty(LangType))
                return;

            ProcessSMS();
        }

        //private void OnMouseWheelScaleCommand(object pControl) {
        //    if (pControl is ItemsControl) {

        //        double ScaleRate = 1.03;

        //        var _itemControl = pControl as ItemsControl;
        //        var _scaleTransform = _itemControl.LayoutTransform as ScaleTransform;

        //        if (e.Delta > 0) {
        //            _scaleTransform.ScaleX *= ScaleRate;
        //            _scaleTransform.ScaleY *= ScaleRate;
        //        }
        //        else {
        //            _scaleTransform.ScaleX /= ScaleRate;
        //            _scaleTransform.ScaleY /= ScaleRate;
        //        }
        //    }
        //}
        #endregion private functions
    }
}