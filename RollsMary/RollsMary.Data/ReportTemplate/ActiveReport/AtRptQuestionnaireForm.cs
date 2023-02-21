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
    public partial class AtRptQuestionnaireForm : DataDynamics.ActiveReports.ActiveReport
    {
        private dynamic _queFormData;

        public AtRptQuestionnaireForm()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();

            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            //float _left = float.Parse("0.43");
            //float _top = float.Parse("0.43");
            //float _right = float.Parse("0.2");
            //float _bottom = float.Parse("0.43");
            //this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
        }

        public void SetParam(object _data) {
            if (_data is GetRptAccQueFormDataResult) {
                _queFormData = _data as GetRptAccQueFormDataResult;
            } else if (_data is GetRptAccQueFormDataByDateResult) {
                _queFormData = _data as GetRptAccQueFormDataByDateResult;
            }
        }

        private void pageFooter_Format(object sender, EventArgs e) {
            txtHandledByName.Text = _queFormData.wHandledByName;
            txtApprovedByName.Text = _queFormData.wApprovedByName;
        }

        private void pageHeader_Format(object sender, EventArgs e) {
            txtAgentCode.Text = _queFormData.wAgentCode_Display;
            txtAgentName.Text = _queFormData.wCName;
            txtLocation.Text = _queFormData.wCompCName;
            txtCreateDate.Text = _queFormData.wCreateDate == null ? "" : _queFormData.wCreateDate.ToString(ConstantString.STR_DATE);


            // Q1
            CheckField(lbQ1_Friend, _queFormData.wQ1_Friend);
            CheckField(lbQ1_Dvertisement, _queFormData.wQ1_Dvertisement);
            CheckField(lbQ1_TravelGuideline, _queFormData.wQ1_TravelGuideline);
            CheckField(lbQ1_Other, _queFormData.wQ1_Other);

            lbQ1Str_Other.Visible = _queFormData.wQ1_OtherStr == "" ? false : true;
            txtQ1_Other.Visible = _queFormData.wQ1_OtherStr == "" ? false : true;
            txtQ1_Other.Text = _queFormData.wQ1_OtherStr;


            // Q2
            CheckField(lbQ2_Unsatisfied, _queFormData.wQ2_Unsatisfied);
            CheckField(lbQ2_Normal, _queFormData.wQ2_Normal);
            CheckField(lbQ2_Satisfied, _queFormData.wQ2_Satisfied);
            CheckField(lbQ2_Excellent, _queFormData.wQ2_Excellent);


            // Q3
            CheckField(lbQ3_Unsatisfied, _queFormData.wQ3_Unsatisfied);
            CheckField(lbQ3_Normal, _queFormData.wQ3_Normal);
            CheckField(lbQ3_Satisfied, _queFormData.wQ3_Satisfied);
            CheckField(lbQ3_Excellent, _queFormData.wQ3_Excellent);


            // Q4
            CheckField(lbQ4_RoomRes, _queFormData.wQ4_RoomRes);
            CheckField(lb4_AirticketBook, _queFormData.wQ4_AirticketBook);
            CheckField(lbQ4_FerryBook, _queFormData.wQ4_FerryBook);
            CheckField(lbQ4_HelicopterBook, _queFormData.wQ4_HelicopterBook);
            CheckField(lbQ4_ConcertBook, _queFormData.wQ4_ConcertBook);
            CheckField(lbQ4_MealBook, _queFormData.wQ4_MealRes);
            CheckField(lbQ4_Other, _queFormData.wQ4_Other);

            lbQ4Str_Other.Visible = _queFormData.wQ4_OtherStr == "" ? false : true;
            txtQ4_Other.Visible = _queFormData.wQ4_OtherStr == "" ? false : true;
            txtQ4_Other.Text = _queFormData.wQ4_OtherStr;

            // Q5
            CheckField(lbQ5_Unsatisfied, _queFormData.wQ5_Unsatisfied);
            CheckField(lbQ5_Normal, _queFormData.wQ5_Normal);
            CheckField(lbQ5_Satisfied, _queFormData.wQ5_Satisfied);
            CheckField(lbQ5_Excellent, _queFormData.wQ5_Excellent);
            
        }

        private void detail_Format(object sender, EventArgs e) {
        }

        private void CheckField(Label txb, string checkData) {
            if (checkData == null || checkData == "") return;
            
            if (checkData == "Y") {
                txb.BackColor = System.Drawing.Color.Aquamarine;
            } else {
                txb.BackColor = System.Drawing.Color.Transparent;
            }
        }
    }
}
