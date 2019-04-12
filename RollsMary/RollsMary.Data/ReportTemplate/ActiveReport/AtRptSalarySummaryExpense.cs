using System;
using System.Collections;
using System.Collections.Generic;
using System.ComponentModel;
using System.Drawing;
using System.Linq;

using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;

using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using RollsMary.Wcf.Data.DataContext.ReportContext;

namespace RollsMary.Wcf.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummaryExpense
    /// </summary>
    public partial class AtRptSalarySummaryExpense: DataDynamics.ActiveReports.ActiveReport {
 

        public AtRptSalarySummaryExpense() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";          
            this.PageSettings.Orientation = PageOrientation.Landscape;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            float _left = float.Parse("0.1");
            float _top = float.Parse("0.1");
            float _right = float.Parse("0.1");
            float _bottom = float.Parse("0.2");
            this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
        }

        private void reportFooter1_Format(object sender, EventArgs e) {
        }

        private void detail_Format(object sender, EventArgs e) {
            if (txtdtlGrp.Text == "1"){
                txtAirTicketQty.Left = 1.666F;
                txtAirTicketAmt.Left = 2.011F;
                txtDrinkQty.Left = 2.655F;
                txtDrinkAmt.Left = 3F;
                txtOtherQty.Left = 3.644F;
                txtOtherAmt.Left = 3.989F;
                txtInternalQty.Left = 4.633F;
                txtInternalAmt.Left = 4.978F;
                txtExternalQty.Left = 5.622F;
                txtExternalAmt.Left = 5.967F;
                txtTotalAmt.Left = 6.61F;
            }
        }

        private void groupHeader1_Format(object sender, EventArgs e) {            
            showColumns(this.txtGrp.Text);
        }
        private void showColumns(string pGrp) {
            if (pGrp == "0") {
                lblGrpName.Text = "澳門消費";                               
            }
            else {
                lblGrpName.Text = "環球消費";
                lblShip.Visible = false;
                lblShipQty.Visible = false;
                lblShipAmt.Visible = false;
                txtShipQty.Visible = false;
                txtShipAmt.Visible = false;
                lblHP.Visible = false;
                lblHPQty.Visible = false;
                lblHPAmt.Visible = false;
                txtHPQty.Visible = false;
                txtHPAmt.Visible = false;
                lblTicket.Visible = false;
                lblTicketQty.Visible = false;
                lblTicketAmt.Visible = false;
                txtTicketQty.Visible = false;
                txtTicketAmt.Visible = false;
                lblCar.Visible = false;
                lblCarQty.Visible = false;
                lblCarAmt.Visible = false;
                txtCarQty.Visible = false;
                txtCarAmt.Visible = false;
                lblAirTicket.Left = lblAirTicketQty.Left = 1.666F;
                lblAirTicketAmt.Left = 2.011F;
                lblDrink.Left = lblDrinkQty.Left = 2.655F;      
                lblDrinkAmt.Left = 3F;                
                lblOther.Left = lblOtherQty.Left = 3.644F;
                lblOtherAmt.Left = 3.989F;
                lblInternal.Left =lblInternalQty.Left = 4.633F;
                lblInternalAmt.Left = 4.978F;
                lblExternal.Left = lblExternalQty.Left = 5.622F;
                lblExternalAmt.Left = 5.967F;
                lblTotalAmt.Left = 6.61F;
            }

        }
            
    }
}
