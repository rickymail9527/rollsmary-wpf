using System.Collections.Generic;
using RollsMary.Base.SystemClass;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Base.Model {

    /// <summary>
    /// Lst for every page for on / off checking
    /// </summary>
    public class SearchPanelModel {

        public SearchControl pControl { get; set; }

        private int _pSeq;
        public int pSeq {
            get { return _pSeq; }
            set {
                if (value > ConstantString.MaxSearchPanelSeq) {
                    if (SysInfo.MoreThanMaxSearchPanelSeq <= ConstantString.MaxSearchPanelSeq) {
                        SysInfo.MoreThanMaxSearchPanelSeq = ConstantString.MaxSearchPanelSeq;
                    }
                    if (SysInfo.MoreThanMaxSearchPanelSeq >= ConstantString.MaxSearchPanelSeq + 10) {
                        SysInfo.MoreThanMaxSearchPanelSeq = ConstantString.MaxSearchPanelSeq;
                    }
                    SysInfo.MoreThanMaxSearchPanelSeq++;
                    value = SysInfo.MoreThanMaxSearchPanelSeq;
                }
                _pSeq = value;
            }
        }

        public bool pVisibility { get; set; }

        public ParentPanel pParentPanel { get; set; }

        public string pName { get; set; }

        #region AgentCode

        public string _pAgentCode_Text = Lang.global_txtAgent;
        public string pAgentCode_Text { get { return _pAgentCode_Text; } set { _pAgentCode_Text = value; } }

        #endregion AgentCode

        #region AgentList

        public string _pAgentList_Text = Lang.wAgentCode;
        public string pAgentList_Text { get { return _pAgentList_Text; } set { _pAgentList_Text = value; } }

        #endregion AgentList

        #region Company

        private bool _pCompIsShowLocation = true;

        public bool pCompIsShowLocation { get { return _pCompIsShowLocation; } set { _pCompIsShowLocation = value; } }

        private bool _pCompIsShowComp = false;

        public bool pCompIsShowComp { get { return _pCompIsShowComp; } set { _pCompIsShowComp = value; } }

        private bool _pCompIsShowCurrCode = true;

        public bool pCompIsShowCurrCode { get { return _pCompIsShowCurrCode; } set { _pCompIsShowCurrCode = value; } }

        private bool _pCompIsShowChipCode = false;

        public bool pCompIsShowChipCode { get { return _pCompIsShowChipCode; } set { _pCompIsShowChipCode = value; } }

        private bool _pCompIsShowDropDownComp = true;

        public bool pCompIsShowDropDownComp { get { return _pCompIsShowDropDownComp; } set { _pCompIsShowDropDownComp = value; } }

        private bool _pCompIsShowAllLocation = true;

        public bool pCompIsShowAllLocation { get { return _pCompIsShowAllLocation; } set { _pCompIsShowAllLocation = value; } }

        private bool _pCompIsShowAllCompany = true;

        public bool pCompIsShowAllCompany { get { return _pCompIsShowAllCompany; } set { _pCompIsShowAllCompany = value; } }

        private bool _pCompIsShowBPlayCompany = false;
        public bool pCompIsShowBPlayCompany { get { return _pCompIsShowBPlayCompany; } set { _pCompIsShowBPlayCompany = value; } }

        private bool _pIsCompanyAll = false;

        public bool pIsCompanyAll { get { return _pIsCompanyAll; } set { _pIsCompanyAll = value; } }

        private bool _pIsShowChipType = false;

        public bool pIsShowChipType { get { return _pIsShowChipType; } set { _pIsShowChipType = value; } }

        private bool _pIsShowPlayType = false;

        public bool pIsShowPlayType { get { return _pIsShowPlayType; } set { _pIsShowPlayType = value; } }

        private bool _pIsShowDoubleIdentity = false;

        public bool pIsShowDoubleIdentity { get { return _pIsShowDoubleIdentity; } set { _pIsShowDoubleIdentity = value; } }

        private bool _pIsShowAllCurrency = false;

        public bool pIsShowAllCurrency { get { return _pIsShowAllCurrency; } set { _pIsShowAllCurrency = value; } }
        #endregion Company

        #region Date

        private string _pDate_DateText = Lang.wDate;
        public string pDate_DateText { get { return _pDate_DateText; } set { _pDate_DateText = value; } }

        private string _pDate_YearMthText = Lang.wYearMth;
        public string pDate_YearMthText { get { return _pDate_YearMthText; } set { _pDate_YearMthText = value; } }

        private string _pDate_YearText = Lang.wYear;
        public string pDate_YearText { get { return _pDate_YearText; } set { _pDate_YearText = value; } }


        private bool _pDateIsShowDate = false;
        public bool pDateIsShowDate { get { return _pDateIsShowDate; } set { _pDateIsShowDate = value; } }

        private bool _pDateIsShowYearMth = false;
        public bool pDateIsShowYearMth { get { return _pDateIsShowYearMth; } set { _pDateIsShowYearMth = value; } }

        private bool _pDateIsShowYear = false;
        public bool pDateIsShowYear { get { return _pDateIsShowYear; } set { _pDateIsShowYear = value; } }

        #endregion Date

        #region DateTime Period

        private string _pDatePeriod_txtDatePeriod = Lang.global_txtDatePeriod;
        public string pDatePeriod_txtDatePeriod { get { return _pDatePeriod_txtDatePeriod; } set { _pDatePeriod_txtDatePeriod = value; } }

        private bool _pDatePeriod_IsShowDateShift = true;
        public bool pDatePeriod_IsShowDateShift { get { return _pDatePeriod_IsShowDateShift; } set { _pDatePeriod_IsShowDateShift = value; } }

        private bool _pDatePeriod_IsShowTime = true;
        public bool pDatePeriod_IsShowTime { get { return _pDatePeriod_IsShowTime; } set { _pDatePeriod_IsShowTime = value; } }

        private bool _pDatePeriod_HasAllCompShift = true;
        public bool pDatePeriod_HasAllCompShift { get { return _pDatePeriod_HasAllCompShift; } set { _pDatePeriod_HasAllCompShift = value; } }

        #endregion

        #region DateShift

        private string _pDateShift_Text = string.Empty;
        public string pDateShift_Text { get { return _pDateShift_Text; } set { _pDateShift_Text = value; } }

        #endregion

        #region UcList
        private bool _pUcList_IsShowAllOption = false;

        private string _pUcList_ItemListName = "";
        private string _pUcPhotoUploadVM_Title = "";

        private List<Option> _pUcList_ItemList;

        private UcListShowType _pUcList_ShowType = UcListShowType.ListBox;

        private System.Windows.Controls.SelectionMode _pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single;


        public bool pUcList_IsShowAllOption { get { return _pUcList_IsShowAllOption; } set { _pUcList_IsShowAllOption = value; } }

        public string pUcList_ItemListName { get { return _pUcList_ItemListName; } set { _pUcList_ItemListName = value; } }
        public string pUcPhotoUploadVM_Title { get { return _pUcPhotoUploadVM_Title; } set { _pUcPhotoUploadVM_Title = value; } }

        public List<Option> pUcList_ItemList { get { return _pUcList_ItemList; } set { _pUcList_ItemList = value; } }

        public UcListShowType pUcList_ShowType { get { return _pUcList_ShowType; } set { _pUcList_ShowType = value; } }

        public System.Windows.Controls.SelectionMode pUcList_SelectionMode { get { return _pUcList_SelectionMode; } set { _pUcList_SelectionMode = value; } }

        #endregion UcList

        #region Text

        private string _pText_Text = string.Empty;
        public string pText_Text { get { return _pText_Text; } set { _pText_Text = value; } }

        private TextType _pText_Type = TextType.NORMAL;
        public TextType pText_Type {
            get { return _pText_Type; }
            set {
                _pText_Type = value;
                if (_pText_Type == TextType.YEARMTH) {
                    pText_MaxLength = 6;
                }
            }
        }

        public MaskType pText_MaskType {
            get {
                switch (pText_Type) {
                    case TextType.UPPER:
                    case TextType.LOWER:
                    case TextType.NORMAL:
                        return MaskType.Any;
                    case TextType.YEARMTH:
                        return MaskType.YearMth;
                    default:
                        return MaskType.Any;
                }
            }
        }

        private string _pText_Text_Ext = string.Empty;
        public string pText_Text_Ext { get { return _pText_Text_Ext; } set { _pText_Text_Ext = value; } }

        private int _pText_MaxLength = -1;
        public int pText_MaxLength { get { return _pText_MaxLength; } set { _pText_MaxLength = value; } }

        private bool _pIsEnable = true;
        public bool pIsEnable { get { return _pIsEnable; } set { _pIsEnable = value; } }

        #endregion

        #region CheckBox

        private string _pCheckBox_Text = string.Empty;
        public string pCheckBox_Text { get { return _pCheckBox_Text; } set { _pCheckBox_Text = value; } }

        private string _pCheckBox_Content = string.Empty;
        public string pCheckBox_Content { get { return _pCheckBox_Content; } set { _pCheckBox_Content = value; } }

        #endregion

        #region UcIntRange

        private string _pUcIntRange_Text = string.Empty;
        public string pUcIntRange_Text { get { return _pUcIntRange_Text; } set { _pUcIntRange_Text = value; } }

        #endregion

        #region AutoComplete
        private string _pAutoComplete_Text = string.Empty;
        public string pAutoComplete_Text { get { return _pAutoComplete_Text; } set { _pAutoComplete_Text = value; } }

        private List<Option> _pautoCompleteProvider;
        public List<Option> pAutoCompleteProvider {
            get { return _pautoCompleteProvider; }
            set { _pautoCompleteProvider = value; }
        }
        #endregion

        //#region RadioGrp


        //private string _pRadioGrp_Text = string.Empty;
        //public string pRadioGrp_Text { get { return _pRadioGrp_Text; } set { _pRadioGrp_Text = value; } }

        //private List<RadioButtonControl> _pRadioButtonControlsSource = new List<RadioButtonControl>();
        //public List<RadioButtonControl> pRadioButtonControlsSource { get { return _pRadioButtonControlsSource; } set { _pRadioButtonControlsSource = value; } }

        //#endregion
    }
    public enum SearchControl {
        AgentCode,
        AgentCode2,
        AgentListCode,
        Role,
        CurrCode,
        Location,
        Company,
        Company2,
        UsrId,

        Date,
        Date2,
        Date3,
        Date4,
        DateTimePeriod,
        DateTimePeriod2,
        DateTimePeriod3,
        DateTimePeriod4,

        DateShift,

        UcList1,
        UcList2,
        UcList3,
        UcList4,
        UcList5,
        UcList6,
        UcList7,
        UcList8,
        UcList9,
        UcList10,
        UcList11,
        UcList12,
        UcList13,
        UcList14,
        UcList15,
        UcList16,
        UcList17,
        UcList18,
        UcList19,
        UcList20,

        Text1,
        Text2,
        Text3,
        Text4,
        Text5,
        Text6,
        Text7,

        CheckBox1,
        CheckBox2,
        CheckBox3,
        CheckBox4,
        CheckBox5,

        CheckBox6,
        CheckBox7,
        CheckBox8,
        CheckBox9,
        CheckBox10,

        CheckBox11,
        CheckBox12,
        CheckBox13,
        CheckBox14,
        CheckBox15,

        CheckBox16,
        CheckBox17,
        CheckBox18,
        CheckBox19,
        CheckBox20,

        CheckBox21,
        CheckBox22,
        CheckBox23,
        CheckBox24,
        CheckBox25,

        UcIntRange,
        UcIntRange2,
        UcIntRange3,
        UcIntRange4,
        UcIntRange5,
        UcIntRange6,
        UcIntRange7,
        UcIntRange8,
        UcIntRange9,
        UcIntRange10,
        UcIntRange11,
        UcIntRange12,
        UcIntRange13,

        //RadioGrp1,
        UcCustomerID,

        UcCustomer,
        UcDepartment,
        UcPhotoUpload,

        AutoCompleteTextBox1,
        AutoCompleteTextBox2,
        AutoCompleteTextBox3


    }

    public enum ParentPanel {
        NormalPanel,
        AdvPanel
    }

    public enum UcListShowType {
        ListBox,
        ComboBox,
        CheckBox,
        CheckList,
        ComboCheckBox
    }

    public enum TextType {
        UPPER,
        LOWER,
        NORMAL,
        YEARMTH
    }
}