////////////////////////////////////////////////////////////////////////////////
// Copyright (c) Datacard Corporation.  All Rights Reserved.
//
// XPS Card Printer SDK csharp 'emboss_indent' sample
////////////////////////////////////////////////////////////////////////////////
using System;
using System.Drawing;
using System.Drawing.Printing;
using System.IO;
using System.Printing;
using System.Xml;
using dxp01sdk;

public class CardPrinterOptions {
    /// <summary>
    /// Required. eg "XPS Card Printer"
    /// </summary>
    public string PrinterName = "XPS Card Printer";
    /// <summary>
    /// Optional. Defaults to "1"
    /// </summary>
    public string HopperID = string.Empty;
    /// <summary>
    /// Poll for job completion. Optional, defaults to false
    /// </summary>
    public bool PollForJobCompletion = false;
    /// <summary>
    /// Display the print ticket data. Default is no display
    /// </summary>
    public bool DisplayPrintTicket = false;
    /// <summary>
    /// Disable topping
    /// </summary>
    public bool DisableTopping = false;
    /// <summary>
    /// Card Number to emboss
    /// </summary>
    public string CardNumber = "";
    /// <summary>
    /// Agent Code to emboss
    /// </summary>
    public string AgentCode = "";
    /// <summary>
    /// Agent Name to emboss
    /// </summary>
    public string AgentName = "";

    public string Validate() {
        string _rtnErrStr = "";

        // if hopperID is an empty string, that is OK
        if (HopperID != "") {
            if (
                HopperID != "1" &&
                HopperID != "2" &&
                HopperID != "3" &&
                HopperID != "4" &&
                HopperID != "5" &&
                HopperID != "6" &&
                HopperID != "exception") {
                _rtnErrStr = $"invalid hopperID: {HopperID}";
                Console.WriteLine(_rtnErrStr);
            }
        }

        if(string.IsNullOrEmpty(CardNumber)) {
            _rtnErrStr = "card number is not provided";
            Console.WriteLine(_rtnErrStr);
        }

        if (string.IsNullOrEmpty(AgentName)) {
            _rtnErrStr = "agent name is not provided";
            Console.WriteLine(_rtnErrStr);
        }

        if (string.IsNullOrEmpty(AgentCode)) {
            _rtnErrStr = "agent code is not provided";
            Console.WriteLine(_rtnErrStr);
        }

        return _rtnErrStr;
    }
}

internal class EmbossIndentDocument : PrintDocument, IDisposable {
    private CardPrinterOptions _cardPrinterOptions;

    public EmbossIndentDocument(CardPrinterOptions cardPrinterOptions) {
        _cardPrinterOptions = cardPrinterOptions;
        DocumentName = "emboss indent document";
        PrinterSettings.PrinterName = cardPrinterOptions.PrinterName;
        PrintController = new StandardPrintController();
        BeginPrint += new PrintEventHandler(OnBeginPrint);
        PrintPage += new PrintPageEventHandler(OnPrintPage);
    }

    public void Dispose() {
        BeginPrint -= new PrintEventHandler(OnBeginPrint);
        PrintPage -= new PrintPageEventHandler(OnPrintPage);
    }

    public void OnBeginPrint(object sender, PrintEventArgs printEventArgs)
    {
        // prepare the PrintTicket for the entire print job.
        PrintQueue printQueue = new PrintQueue(new LocalPrintServer(), PrinterSettings.PrinterName);
        PrintTicket deltaPrintTicket = new PrintTicket();
        deltaPrintTicket.Duplexing = Duplexing.OneSided;
        deltaPrintTicket.CopyCount = 1;
        deltaPrintTicket.PageOrientation = PageOrientation.Landscape;

        ValidationResult validationResult = printQueue.MergeAndValidatePrintTicket(
           printQueue.UserPrintTicket,
           deltaPrintTicket);

        string xmlString = PrintTicketXml.Prefix;

        xmlString += _cardPrinterOptions.DisableTopping ?
           PrintTicketXml.ToppingOff : PrintTicketXml.ToppingOn;

        xmlString += PrintTicketXml.Suffix;

        // prepare to merge our PrintTicket xml into an actual PrintTicket:
        XmlDocument xmlDocument = new XmlDocument();
        xmlDocument.LoadXml(xmlString);
        MemoryStream memoryStream = new MemoryStream();
        xmlDocument.Save(memoryStream);
        memoryStream.Position = 0;
        deltaPrintTicket = new PrintTicket(memoryStream);

        validationResult = printQueue.MergeAndValidatePrintTicket(
           validationResult.ValidatedPrintTicket,
           deltaPrintTicket);

        printQueue.UserPrintTicket = validationResult.ValidatedPrintTicket;

        if (_cardPrinterOptions.DisplayPrintTicket)
        {
            Util.DisplayPrintTicket(validationResult.ValidatedPrintTicket);
        }

        // IMPORTANT: this Commit() call sets the driver's 'Printing Preferences'
        // on this machine:
        printQueue.Commit();
    }

    private void OnPrintPage(object sender, PrintPageEventArgs pageEventArgs)
    {
        string text = string.Empty;

        // emit all emboss + indent data driver escape strings. the font and
        // brush are not significant; just needed for the DrawString() call.
        using (Font font = new Font("Arial", 8))
        using (SolidBrush brush = new SolidBrush(Color.Black)) {
            text = "~EM%2;420;700;" + _cardPrinterOptions.CardNumber;
            pageEventArgs.Graphics.DrawString(text, font, brush, 50, 50);

            text = "~EM%1;1050;500;" + _cardPrinterOptions.AgentName;
            pageEventArgs.Graphics.DrawString(text, font, brush, 50, 50);

            text = "~EM%1;1050;350;" + _cardPrinterOptions.AgentCode;
            pageEventArgs.Graphics.DrawString(text, font, brush, 50, 50);
        }
    }
}

public class EntrustCardPrinterProcess: IDisposable {
    EmbossIndentDocument _printDocument;

    public void Dispose() {
        if (_printDocument != null) {
            _printDocument.Dispose();
            _printDocument = null;
        }
    }

    public bool ActionEmboss(CardPrinterOptions cardPrinterOptions) {
        bool rtn = true;

        string cardPrinterOptionsErrStr = cardPrinterOptions.Validate();

        if (cardPrinterOptionsErrStr != "") {
            throw new Exception($"Invalid printer option(s): {cardPrinterOptionsErrStr}");
        }

        BidiSplWrap bidiSpl = null;
        int printerJobID = 0;

        try {
            bidiSpl = new BidiSplWrap();

            string bindDeviceErrMsg = bidiSpl.BindDevice(cardPrinterOptions.PrinterName);

            if (bindDeviceErrMsg != "") {
                throw new Exception($"Cannot bind device {cardPrinterOptions.PrinterName}: {bindDeviceErrMsg}");
            }

            string driverVersion = bidiSpl.GetPrinterData(strings.SDK_VERSION);
            Console.WriteLine("driver version: " + Util.ParseDriverVersionXML(driverVersion) + Environment.NewLine);

            string printerOptionsXML = bidiSpl.GetPrinterData(strings.PRINTER_OPTIONS2);
            PrinterOptionsValues printerOptionsValues = Util.ParsePrinterOptionsXML(printerOptionsXML);

            if ("Installed" != printerOptionsValues._moduleEmbosser) {
                throw new Exception(cardPrinterOptions.PrinterName + ": embosser is not present.");
            }

            if ("Ready" != printerOptionsValues._printerStatus && "Busy" != printerOptionsValues._printerStatus) {
                throw new Exception(cardPrinterOptions.PrinterName + " is not ready. status: " + printerOptionsValues._printerStatus);
            }

            string hopperID = "1";

            printerJobID = Util.StartJob(
                bidiSpl,
                (cardPrinterOptions.HopperID.Length > 0) ? cardPrinterOptions.HopperID : hopperID);

            _printDocument = new EmbossIndentDocument(cardPrinterOptions);
            _printDocument.Print();

            Util.WaitForWindowsJobID(bidiSpl, cardPrinterOptions.PrinterName);
            bidiSpl.SetPrinterData(strings.ENDJOB);

            if (cardPrinterOptions.PollForJobCompletion) {
                Util.PollForJobCompletion(bidiSpl, printerJobID);
            }
        } catch (BidiException e) {
            Console.WriteLine(e.Message);
            Util.CancelJob(bidiSpl, e.PrinterJobID, e.ErrorCode);

            throw e;
        } catch (Exception e) {
            Console.WriteLine(e.Message);
            if (0 != printerJobID) {
                Util.CancelJob(bidiSpl, printerJobID, 0);
            }

            throw e;
        } finally {
            try {
                bidiSpl.UnbindDevice();
            }
            catch (Exception e) {
                //Nothing can do here, and no one want to know this exception
            }
        }

        return rtn;
    }
}