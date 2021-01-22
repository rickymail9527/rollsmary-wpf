using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace RollexSupportTools.Models {

    public class ReCalAgentBalModel {

        [Required]
        [Display(Name = "txtAgentCodeIn", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public string wAgentCodeIn { get; set; }

        [Required]
        [Display(Name = "txtCompNo", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public int wCompNo { get; set; }

        [Required]
        [Display(Name = "txtCurrency", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public string wCurrency { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtOldStoreCashChip", ResourceType = typeof(Resources.Lang))]
        public double oldStoreCashChip { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtOldMthInterestAmt", ResourceType = typeof(Resources.Lang))]
        public double oldMthInterestAmt { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtOldCapitalAmt", ResourceType = typeof(Resources.Lang))]
        public double oldCapitalAmt { get; set; }

        //spz model
        [Required]
        [Display(Name = "txtOldFreezeAmt", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public double oldFreezeAmt { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtOldYellowAmt", ResourceType = typeof(Resources.Lang))]
        public double oldYellowAmt { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtOldOperateAmt", ResourceType = typeof(Resources.Lang))]
        public double oldOperateAmt { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtOldHoldChip", ResourceType = typeof(Resources.Lang))]
        public double oldHoldChip { get; set; }

        [Required]
        [Display(Name = " ")]
        [DataType(DataType.Text)]
        public string wSep { get; set; }

        [Required]
        [Display(Name = "txtNewStoreCashChip", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public double wBal { get; set; }

        [Required]
        [Display(Name = "txtNewMthInterestAmt", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public double newMthInterestAmt { get; set; }

        [Required]
        [Display(Name = "txtNewFreezeAmt", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public double newFreezeAmt { get; set; }
        [Required]
        [Display(Name = "txtNewYellowAmt", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public double newYellowAmt { get; set; }
        [Required]
        [Display(Name = "txtNewCapitalAmt", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public double newCapitalAmt { get; set; }
        [Required]
        [Display(Name = "txtNewHoldChipAmt", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public double newHoldChipAmt { get; set; }
    }
}