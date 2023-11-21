using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcLevelSetViewModel : ViewModelBase, IShortItem {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcLevelSetViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCLEVELSET;
            ModuleTitle = "Uc LevelSet";
        }

        #region "getters and setters"

        public List<mLevelSetModel> LevelSetResult {
            get {
                if (IsReport) {
                    List<mLevelSetModel> _rtn = new List<mLevelSetModel>(Func.Get_LevelSet(ConstantString.CHECKBOXVALUE_N, true));

                    return _rtn.Where(q => IsRpt_Share_Level == true || !new int[] { 2, 3 }.Contains(q.wAgentLevel)).ToList();
                } else {
                    return Func.Get_LevelSet(ConstantString.CHECKBOXVALUE_N, true);
                }
            }
        }

        private mLevelSetModel _selectedLevelSet;

        public mLevelSetModel SelectedLevelSet {
            get { return _selectedLevelSet; }
            set {
                Set(() => SelectedLevelSet, ref _selectedLevelSet, value);
                /// <summary>
                ///  if AgentLevel = 0 ,
                ///- allow to select AgentCode & ShowSubLevel
                ///-   AgentCode not allow empty
                ///- ShowSubLevel allow only N & Y

                ///if AgentLevel is 1 or 2
                ///- not allow to select AgentCode & ShowSubLevel
                ///- AgentCode set to empty
                ///- showSubLevel must be 'G'

                ///if AgentLevel is 3 or 4
                ///- not allow to select AgentCode
                ///- AgentCode set to empty
                ///- showSubLevel can be 'N' or 'G'
                /// N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
                /// </summary>
                /// <param name="sender"></param>
                /// <param name="e"></param>
                if (value != null) {
                    int _wAgentLevel = value.wAgentLevel;
                    if (_wAgentLevel == ConstantString.INTVALUE_0) {
                        wEnableRbStanda = true;
                        wEnableRbNameShow = true;
                        wEnableRbNameHidden = false;
                        wRbStanda = true;
                    } else if (_wAgentLevel == ConstantString.INTVALUE_1 || _wAgentLevel == ConstantString.INTVALUE_2) {
                        wEnableRbStanda = false;
                        wEnableRbNameShow = false;
                        wEnableRbNameHidden = true;
                        wRbNameHidden = true;
                    } else if (_wAgentLevel == ConstantString.INTVALUE_3 || _wAgentLevel == ConstantString.INTVALUE_4) {
                        wEnableRbStanda = true;
                        wEnableRbNameShow = false;
                        wEnableRbNameHidden = true;
                        wRbStanda = true;
                    }
                }
            }
        }

        private int _wAgentLevel = ConstantString.INTVALUE_0;

        public int wAgentLevel {
            get { return _wAgentLevel; }
            set {
                Set(() => wAgentLevel, ref _wAgentLevel, value);
            }
        }

        private string _wShowSubLevel;

        public string wShowSubLevel {
            get {
                if (string.IsNullOrEmpty(_wShowSubLevel)) return String.Empty;
                return _wShowSubLevel;
            }
            set {
                Set(() => wShowSubLevel, ref _wShowSubLevel, value);
            }
        }

        private bool _wRbStanda;

        public bool wRbStanda {
            get { return _wRbStanda; }
            set {
                Set(() => wRbStanda, ref _wRbStanda, value);
                if (value != null && value)
                    wShowSubLevel = ConstantString.CHECKBOXVALUE_N;
            }
        }

        private bool _wRbNameShow;

        public bool wRbNameShow {
            get { return _wRbNameShow; }
            set {
                Set(() => wRbNameShow, ref _wRbNameShow, value);
                if (value != null && value)
                    wShowSubLevel = ConstantString.CHECKBOXVALUE_Y;
            }
        }

        private bool _wRbNameHidden;

        public bool wRbNameHidden {
            get { return _wRbNameHidden; }
            set {
                Set(() => wRbNameHidden, ref _wRbNameHidden, value);
                if (value != null && value)
                    wShowSubLevel = ConstantString.SUBLEVLE_G;
            }
        }

        private bool _wEnableRbStanda;

        public bool wEnableRbStanda {
            get { return _wEnableRbStanda; }
            set {
                Set(() => wEnableRbStanda, ref _wEnableRbStanda, value);
            }
        }

        private bool _wEnableRbNameShow;

        public bool wEnableRbNameShow {
            get { return _wEnableRbNameShow; }
            set {
                Set(() => wEnableRbNameShow, ref _wEnableRbNameShow, value);
            }
        }

        private bool _wEnableRbNameHidden;

        public bool wEnableRbNameHidden {
            get { return _wEnableRbNameHidden; }
            set {
                Set(() => wEnableRbNameHidden, ref _wEnableRbNameHidden, value);
            }
        }

        private bool __IsReport = false;
        public bool IsReport {
            get { return __IsReport; }
            set { Set(() => IsReport, ref __IsReport, value); }
        }

        private bool __IsRpt_Share_Level = false;
        public bool IsRpt_Share_Level {
            get { return __IsRpt_Share_Level; }
            set { Set(() => IsRpt_Share_Level, ref __IsRpt_Share_Level, value); RaisePropertyChanged("LevelSetResult"); }
        }

        #endregion "getters and setters"

        public string ToString() {
            string _str = string.Empty;
            return _str;
        }

        public ShortSearchPanelItemModel ToShortItem() {
            return new ShortSearchPanelItemModel() { ItemTitle = "", ItemValue = "" };
        }
    }
}