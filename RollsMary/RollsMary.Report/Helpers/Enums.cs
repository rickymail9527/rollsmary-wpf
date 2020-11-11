namespace RollsMary.Report.Helpers {
    public enum ParamType {
        CHECKBOX,
        COMBOBOX,
        MCOMBOBOX,
        /// <summary>
        /// 單選橫排的  listbox
        /// </summary>
        LISTBOX,
        MLISTBOX,
        MCHECKLIST,
        DATEPICKER,
        TEXTBOX,
        AC_TEXTBOX,
        /// <summary>
        /// 公司組件 多選   UcCompanyView.xaml
        /// </summary>
        UC_COMP_L,
        /// <summary>
        /// 公司組件 單選  UcCompanyView.xaml
        /// </summary>
        UC_COMP_D,
        /// <summary>
        /// 只顯示地區內容 UcCompanyView.xaml
        /// </summary>
        UC_DISTIC,
        /// <summary>
        /// agent 組件    UcAgentView.xaml
        /// </summary>
        UC_AGENT,
        /// <summary>
        /// agent 組件 即出咭   UcAgentView.xaml
        /// </summary>
        UC_AGENT_I,
        /// <summary>
        ///  sub agent levelset 選擇組件  UcLevelSetView.xaml
        /// </summary>
        UC_AGENT_R,
        /// <summary>
        ///  agent 組件  UcAgentView.xaml  wAgentCodeIn_CompRelate
        /// </summary>
        UC_LVLSET,
        /// <summary>
        /// 週期控件  UcDateView.xaml
        /// </summary>
        UC_DATE,
        /// <summary>
        /// date period 包含更數  UcDateTimePeriodView.xaml
        /// </summary>
        UC_DATE_P,
        /// <summary>
        /// 使用時間選擇組，用 radiobtn 控制使用哪個控件. 此為包括 UcDateTimePeriodView.xaml, UcDateView.xaml
        /// </summary>
        UC_DATE_R,
        /// <summary>
        /// 使用時間選擇組，用 radiobtn 控制使用哪個控件. 此為包括 UcDateShiftView.xaml, UcDateTimePeriodView.xaml, UcDateView.xaml
        /// </summary>
        UC_DATE_RA,
        /// <summary>
        /// 使用時間選擇組，用 radiobtn 控制使用哪個控件. 此為包括 UcDateShiftView.xaml, UcDateTimePeriodView.xaml, UcDateView.xaml
        /// </summary>
        UC_DATE_YM,
        /// <summary>
        /// date period 不包含更數  UcDateTimePeriodView.xaml 顯示為 日期.. 至..
        /// </summary>
        UC_DATE_DR,
        /// <summary>
        /// date period 不包含更數  UcDateTimePeriodView.xaml 顯示為 日期.. 至..
        /// </summary>
        UC_DATE_PT,
        /// <summary>
        /// date period 不包含更數  UcDateTimePeriodView.xaml 顯示為 日期.. 至..(不顯示時間)
        /// </summary>
        UC_DATE_IS,
        /// <summary>
        /// 使用時間選擇組，用 radiobtn 控制使用哪個控件. 此為包括 UcDateShiftView.xaml, UcDateTimePeriodView.xaml, UcDateView.xaml
        /// </summary>
        UC_DATE_RE,
        /// <summary>
        /// 使用時間選擇組，用 radiobtn 控制使用哪個控件. 此為包括 UcDateShiftView.xaml, UcDateTimePeriodView.xaml, UcDateView.xaml
        /// </summary>
        UC_DATE_CN,
        /// <summary>
        /// 使用時間選擇組，用 radiobtn 控制使用哪個控件. 此為包括 UcDateShiftView.xaml, UcDateTimePeriodView.xaml, UcDateView.xaml
        /// </summary>
        UC_DATE_PD,
        /// <summary>
        /// 搜尋類型, 月息單 UcDepositSearchView.xaml 帶有月息日的輸入
        /// </summary>
        UC_DATE_SD,
        /// <summary>
        /// 搜尋類型，用 UcDateShiftView.xaml 來進行搜尋
        /// </summary>
        UC_DEPS_D,
        /// <summary>
        /// 搜尋類型, 當類型為 M,H,I 時有 text box 用於輸入單編號 UcDepositSearchView.xaml
        /// </summary>
        UC_DEPS_V,
        /// <summary>
        /// 搜尋類型, UcIntRangeView
        /// </summary>
        UC_INT_RA,
        /// <summary>
        /// 客人組件, UcCustomerIDView.xaml
        /// </summary>
        UC_CUST,
        /// <summary>
        /// 匯率, UcMthEndFxRateView.xaml
        /// </summary>
        UC_FXRATE,
        /// <summary>
        /// 查數易上面的Credit Label, UcAgentSummaryLabelListView.xaml
        /// </summary>
        UC_LABEL_C,
        /// <summary>
        /// 查數易上面的Label, UcAgentSummaryLabelListView.xaml
        /// </summary>
        UC_LABEL,

        UC_CAGE,
        /// <summary>
        /// MD部門專用
        /// </summary>
        UC_DEPT,
        /// <summary>
        /// 滿意度問卷, UcQuestionnaireView.xaml
        /// </summary>
        UC_QUE,
        /// <summary>
        /// Search Panel
        /// </summary>
        UC_SEARCH
    }
}
