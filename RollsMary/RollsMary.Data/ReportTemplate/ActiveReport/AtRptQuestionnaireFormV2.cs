using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Media.Imaging;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptAccTypeUpDn.
    /// </summary>
    public partial class AtRptQuestionnaireFormV2 : DataDynamics.ActiveReports.ActiveReport {
        private dynamic _queFormData;

        public AtRptQuestionnaireFormV2() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();

            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            float _left = float.Parse("0.2");
            float _top = float.Parse("0.2");
            float _right = float.Parse("0.2");
            float _bottom = float.Parse("0.2");
            this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
        }

        public void SetParam(object _data) {
            if (_data is GetRptAccQueFormDataV2Result) {
                _queFormData = _data as GetRptAccQueFormDataV2Result;
            } else if (_data is GetRptAccQueFormDataByDateV2Result) {
                _queFormData = _data as GetRptAccQueFormDataByDateV2Result;
            }
        }

        private void pageFooter_Format(object sender, EventArgs e) {
            txtHandledByName.Text = _queFormData.wHandledByName;
            txtLocation.Text = _queFormData.wCompCName;
            txtUpdate.Text = _queFormData.wQuestDate == null ? "" : _queFormData.wQuestDate.ToString(ConstantString.STR_DATE);
        }

        private void pageHeader_Format(object sender, EventArgs e) {
            txtAgentCode.Text = _queFormData.wAgentCode_Display;
            txtAgentName.Text = _queFormData.wCName;
            txtCreateDate.Text = _queFormData.wCreateDate == null ? "" : _queFormData.wCreateDate.ToString(ConstantString.STR_DATE);
        }

        private void detail_Format(object sender, EventArgs e) {
            // Q1
            CheckField(txtQ1_Friend, _queFormData.wQ1_Friend);
            CheckField(txtQ1_Advertisement, _queFormData.wQ1_Advertisement);
            CheckField(txtQ1_TravelGuide, _queFormData.wQ1_TravelGuideline);
            CheckField(txtQ1_Others, _queFormData.wQ1_Others);

            txtQ1_OthersStr.Visible = _queFormData.wQ1_OtherStr == "" ? false : true;
            txtQ1_OthersStr.Text = _queFormData.wQ1_OtherStr;


            // Q2
            CheckField(txtQ2_Food, _queFormData.wQ2_Food);
            CheckField(txtQ2_Accommodation, _queFormData.wQ2_Accommodation);
            CheckField(txtQ2_Transportation, _queFormData.wQ2_Transportation);
            CheckField(txtQ2_Shopping, _queFormData.wQ2_Shopping);
            CheckField(txtQ2_Entertainment, _queFormData.wQ2_Entertainment);
            CheckField(txtQ2_Others, _queFormData.wQ2_Others);

            txtQ2_OthersStr.Visible = _queFormData.wQ2_OtherStr == "" ? false : true;
            txtQ2_OthersStr.Text = _queFormData.wQ2_OtherStr;


            // Q3
            CheckField(txtQ3_HighlySatisfied, _queFormData.wQ3_HighlySatisfied);
            CheckField(txtQ3_Satisfied, _queFormData.wQ3_Satisfied);
            CheckField(txtQ3_Dissatisfied, _queFormData.wQ3_Dissatisfied);
            CheckField(txtQ3_HighlyDissatisfied, _queFormData.wQ3_HighlyDissatisfied);

            if (_queFormData.wQ3_Dissatisfied == "Y") {
                txtQ3_DissatisfiedStr.Visible = _queFormData.wQ3_OtherStr == "" ? false : true;
                txtQ3_DissatisfiedStr.Text = _queFormData.wQ3_OtherStr;
            }

            if (_queFormData.wQ3_HighlyDissatisfied == "Y") {
                txtQ3_HighlyDissatisfiedStr.Visible = _queFormData.wQ3_OtherStr == "" ? false : true;
                txtQ3_HighlyDissatisfiedStr.Text = _queFormData.wQ3_OtherStr;
            }


            // Q4
            CheckField(txtQ4_Dignity, _queFormData.wQ4_Dignity);
            CheckField(txtQ4_Others, _queFormData.wQ4_Diversity);
            CheckField(txtQ4_Innovation, _queFormData.wQ4_Innovation);
            CheckField(txtQ4_Diversity, _queFormData.wQ4_Others);

            txtQ4_OthersStr.Visible = _queFormData.wQ4_OtherStr == "" ? false : true;
            txtQ4_OthersStr.Text = _queFormData.wQ4_OtherStr;

            // Q5
            CheckField(txtQ5_NoComment, _queFormData.wQ5_NoComment);
        }


        private void CheckField(TextBox txb, string checkData) {
            if (checkData == null || checkData == "") return;

            if (checkData == "Y") {
                txb.Text = "✓";
            } else {
                txb.Text = "";
            }
        }
    }
}
