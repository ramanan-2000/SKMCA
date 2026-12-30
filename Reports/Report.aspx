<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Report.aspx.cs" Inherits="Reports_Report" EnableEventValidation="false" %>

<html lang="en">

<head>
    <title>Reports | TRACZO</title>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <!-- Favicon -->
    <link rel="icon" href="../favicon.png" />
    <!-- CSS -->
    <link rel="stylesheet" type="text/css" href="../css/bootstrap.min.css" />
    <link rel="stylesheet" type="text/css" href="../css/sumoselect.min.css">
    <link rel="stylesheet" type="text/css" href="../css/style.css" />
    <link href="../css/changepwd.css" rel="stylesheet" />

    <script type="text/javascript" src="../FUSIONCHARTS/fusioncharts.js"></script>
    <script type="text/javascript" src="../FUSIONCHARTS/themes/fusioncharts.theme.fint.js"></script>
    <script src="../js/jquery-3.6.4.min.js" type="text/javascript"></script>
    <script src="../js/aes.js" type="text/javascript"></script>
    <script src="../js_v1/Report_v2.js"></script>
    <script src="../js/bulk.js" type="text/javascript"></script>
    <script src="../js/ChangePassword1.js" type="text/javascript"></script>
    <telerik:RadCodeBlock ID="RadCodeBlock" runat="server">

        <script type="text/javascript">
            var dataSet = [], ConProtocol = '<%=ConfigurationManager.AppSettings["HTTP"].ToString() %>', ReportUrl = '<%=ConfigurationManager.AppSettings["HTTP"].ToString() %>' + '://' + '<%=ConfigurationManager.AppSettings["EPEServer"].ToString() %>' + ':' + '<%=ConfigurationManager.AppSettings["AppPort"].ToString() %>' + "/Reports/Service/Service.aspx?",
                logUrl = '<%=ConfigurationManager.AppSettings["HTTP"].ToString() %>' + '://' + '<%=ConfigurationManager.AppSettings["EPEServer"].ToString() %>' + ':' + '<%=ConfigurationManager.AppSettings["AppPort"].ToString() %>' + "/Index/Service/ServiceAddTask.aspx?",
                CryptoKey = '<%=ConfigurationManager.AppSettings["CryptoKey"].ToString() %>',
                CryptoPwd = '<%=ConfigurationManager.AppSettings["CryptoIV"].ToString() %>',
                urlPageValidation = '<%=ConfigurationManager.AppSettings["HTTP"].ToString() %>' + '://' + '<%=ConfigurationManager.AppSettings["EPEServer"].ToString() %>' + ':' + '<%=ConfigurationManager.AppSettings["AppPort"].ToString() %>' + "/MasterPage/Service/Service.aspx?",
                RenderAt = 'ChartRenderAt', InnerReport = '1', InnerOption = '1', selDeptIDs = '', PFrom = '', PTo = '', pageSize = 15, pageIndex = 0, OldCatID = 0;
            var InputID = 'txtDeptLocation', selDeptIDs = '', searchLocation = [], selDepts = '';
            var PorterAuditGridID = '<%= GridPorterAudit.ClientID %>';


            var width = ($(window).width() * 70) / 100, ChartHeight = '420';

            $(document).ready(function () {
                InitChangePassword();
                LoadCategory();
                $('#chkBuildingToggle').prop('checked', false);
                $('#selBuildingNo').val('1');
                sessionStorage.setItem('buildingNo', '1');
                selectReport('Report7', 'Cat');
                Sfrom = document.getElementById("<%= HFFrom.ClientID %>").value;
                Sto = document.getElementById("<%= HFTo.ClientID %>").value;
                document.getElementById("txtfromdate").value = Sfrom;
                document.getElementById("txttodate").value = Sto;
                GetReport();


                $('textarea').keypress(function (event) {

                    var regex = new RegExp("^[a-zA-Z0-9]+$");
                    var arrValid = ["*", ","];
                    var key = String.fromCharCode(!event.charCode ? event.which : event.charCode);

                    //alert(key);
                    if (!regex.test(key) && (event.which !== 32) && (!(arrValid.indexOf(key) > -1))) {
                        event.preventDefault();
                        return false;
                    }

                });



                $('input[type=search]').keypress(function (event) {

                    var regex = new RegExp("^[a-zA-Z0-9]+$");
                    var arrValid = ["*", ","];
                    var key = String.fromCharCode(!event.charCode ? event.which : event.charCode);

                    //alert(key);
                    if (!regex.test(key) && (event.which !== 32) && (!(arrValid.indexOf(key) > -1))) {
                        event.preventDefault();
                        return false;
                    }

                });
                return false;

            });

            function GetReport(sender, args) {
                width = ($(window).width() * 70) / 100, ChartHeight = '420';
                ChartType = $('#ChartType').val();
                Sfrom = document.getElementById("txtfromdate");
                Sto = document.getElementById("txttodate");
                $('#trDatewiseFilters').css("display", "none");
                if (InnerReport == 'Report1')
                    SValidate(false, Sfrom, Sto);
                else if (InnerReport == 'Report2')
                    CValidate(false, Sfrom, Sto);
                else if (InnerReport == 'Report3') {
                    TValidate(false, Sfrom, Sto);
                    return false;
                }
                else if (InnerReport == 'Report4') {
                    width = ($(window).width() * 50) / 100, ChartHeight = '390';
                    PValidate(false, Sfrom, Sto);
                    return false;
                }
                else if (InnerReport == 'Report5') {
                    var fileName = ((InnerOption == "OROption1") ? "General_Response_Overruns" : "General_Duration_Overruns");
                    CSValidate(false, Sfrom, Sto, fileName);
                    return false;
                } else if (InnerReport == 'Report6') {
                    var fileName = "General_Resource_Usage";
                    ResouceUsage(false, Sfrom, Sto, fileName);
                    return false;
                } else if (InnerReport == 'Report7') {
                    //$('#trDatewiseFilters').css("display", "table-row");
                    LoadPresetRemarks();
                    Datewise(false, Sfrom, Sto);
                    return false;
                } else if (InnerReport == 'Report8') {

                    var fileName = "General_Resource_Usage";
                    ResouceUsage(false, Sfrom, Sto, fileName);
                    KPIReport(false, Sfrom, Sto);
                    return false;
                }
                else if (InnerReport == 'Report9') {
                    DeptValidate(false, Sfrom, Sto);
                    return false;
                }
                else if (InnerReport == 'Report10') {
                    BindPorterAuditGrid();
                    return false;
                }
                return false;
            }

            function BindGrid() {
                $('.loaderElement').css("display", "inline-block");
                PFrom = document.getElementById("txtfromdate").value + "T00:00";
                PTo = document.getElementById("txttodate").value + "T23:59";
                grid = $find('<%= GridPorter.ClientID %>');
                BindGridPorter();
            }

            function BindDateGrid() {
                $('.loaderElement').css("display", "inline-block");
                PFrom = document.getElementById("txtfromdate").value + "T00:00";
                PTo = document.getElementById("txttodate").value + "T23:59";
                grid = $find('<%= GridReport.ClientID %>');
                BindGridDateWise();
            }


            function DatValidate() {
                var DStatus = $('#selRequestStatus').val();
                Sfrom = document.getElementById("txtfromdate");
                Sto = document.getElementById("txttodate");
                document.getElementById("<%= HFFrom.ClientID %>").value = Sfrom.value;
                document.getElementById("<%= HFTo.ClientID %>").value = Sto.value;
                document.getElementById("<%= RStatus.ClientID %>").value = DStatus;


                var returnValue = DatewiseValidate();
                if (returnValue) {
                    document.getElementById("<%= HFDWExportHeader.ClientID %>").value = BuildHeader();
                    document.getElementById("<%= HFDWSearchQuery.ClientID %>").value = DWQueryBuilder();
                    document.getElementById("<%= HFDeptIDs.ClientID %>").value = selDeptIDs;
                    document.getElementById("<%= HFDeptNames.ClientID %>").value = selDepts;
                    ShowModalPopUp("modalAlert");
                    setTimeout('HideModalPopUp("modalAlert");', 3000);
                }
                return returnValue;
            }


            function BindKPIGrid() {
                $('.loaderElement').css("display", "inline-block");
                PFrom = document.getElementById("txtfromdate").value + "T00:00";
                PTo = document.getElementById("txttodate").value + "T23:59";
                grid = $find('<%= GridKPIReport.ClientID %>');
                BindGridKPI();
            }

            function KPIExport() {
                var DStatus = $('#selRequestStatus').val();
                Sfrom = document.getElementById("txtfromdate");
                Sto = document.getElementById("txttodate");
                document.getElementById("<%= HFFrom.ClientID %>").value = Sfrom.value;
                document.getElementById("<%= HFTo.ClientID %>").value = Sto.value;

                var returnValue = DatewiseValidate();
                if (returnValue) {
                    ShowModalPopUp("modalAlert");
                    KPIReportExport();
                }
            }
            function KPIReportExport() {
                var ESFrom = document.getElementById("txtfromdate").value,
                    ESTo = document.getElementById("txttodate").value,
                    EHeader = "KPI_REPORT(" + HeaderDate(ESFrom) + "_TO_" + HeaderDate(ESTo) + ").xls";
                DynExport(ESFrom, ESTo, "KPI REPORT (" + HeaderDate(ESFrom) + " to " + HeaderDate(ESTo) + ") ", "SP_REPORT_KPI", EHeader, selDeptIDs);
            }


            function ExportAttendance() {
                ShowModalPopUp("modalAlert");
                var ESFrom = document.getElementById("txtfromdate").value,
                    ESTo = document.getElementById("txttodate").value,
                    EHeader = "PORTER_SESSION_DETAILS(" + ESFrom + "_TO_" + ESTo + ").xls";
                DynExport(ESFrom, ESTo, "Porters session details (login/logout times) (" + ESFrom + " to " + ESTo + ") ", "SP_ATTENDANCE_REPORT", EHeader, selDeptIDs);
            }


            function ExportBreaks() {
                ShowModalPopUp("modalAlert");
                var ESFrom = document.getElementById("txtfromdate").value,
                    ESTo = document.getElementById("txttodate").value,
                    EHeader = "PORTER_BREAKS(" + HeaderDate(ESFrom) + "_TO_" + HeaderDate(ESTo) + ").xls";
                DynExport(ESFrom, ESTo, "PORTER BREAKS (" + HeaderDate(ESFrom) + " to " + HeaderDate(ESTo) + ") ", "SP_BREAKS_REPORT", EHeader, selDeptIDs);
            }

            function onBuildingToggleChange() {
                var isChecked = $('#chkBuildingToggle').prop('checked');
                var selectedBuilding = isChecked ? '2' : '1';
                $('#selBuildingNo').val(selectedBuilding);
                sessionStorage.setItem('buildingNo', selectedBuilding);
                $.ajax({
                    url: ReportUrl + 'PROCESS=SETBUILDING&Buildingno=' + selectedBuilding,
                    type: 'POST',
                    data: 'pData',
                    dataType: 'json',
                    success: function () { GetReport(); },
                    error: function () { GetReport(); }
                });
                return false;
            }

        </script>
    </telerik:RadCodeBlock>
    <style type="text/css">
        .Category {
            position: relative;
            height: 80px;
            width: 80px;
            cursor: pointer;
        }


        .categoryOverlay {
            position: absolute;
            bottom: 100%;
            left: 0;
            right: 0;
            background-color: rgb(30, 70, 129);
            overflow: hidden;
            width: 100%;
            height: 0;
            transition: .3s ease !important;
            border-radius: 5px;
        }

        .Category:hover .categoryOverlay {
            bottom: 0;
            height: 100%;
        }

        .categoryText {
            line-height: 1.35;
            color: white;
            font-family: Lucida Console;
            font-size: 12px;
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            -ms-transform: translate(-50%, -50%);
        }

        .MultiPorter {
            display: block;
            margin-top: 15px;
            margin-left: 15px;
            cursor: pointer;
        }

        legend {
            font-size: 1rem !important;
            color: red !important;
            background: white;
            width: 140px;
            padding: 0px 15px;
            font-weight: bold;
        }

        fieldset {
            border: 1px solid gray;
            padding: 15px;
            width: 100%;
        }

        .form-control {
            background-color: white;
        }

        .SumoSelect > .optWrapper > .options li label {
            font-size: 14px !important;
        }

        .SumoSelect .select-all > span, .SumoSelect > .optWrapper.multiple > .options li.opt span {
            position: absolute;
            display: none !important;
            width: 30px;
            top: 0;
            bottom: 0;
            margin-left: -35px;
        }

        .btnOk {
            color: white !important;
            background-color: #2870ff !important;
        }

        .btnCancel {
            color: black !important;
            background-color: #f5f5f5 !important;
        }

        .RadGrid_Metro .rgHeader, .RadGrid_Metro th.rgResizeCol, .RadGrid_Metro .rgMultiHeaderRow th.rgHeader, .RadGrid_Metro .rgMultiHeaderRow th.rgResizeCol {
            border: 0 !important;
            border-bottom: 0px solid #e5e5e5 !important;
            border-left: 0px solid #e5e5e5 !important;
        }

        table#ctl00_ContentMaster_GridReport_ctl00_Header thead tr th:last-child {
            border-radius: 0 10px 10px 0;
            border: none !important;
        }

        .RadGrid_Metro .rgHeader, .RadGrid_Metro .rgHeader a {
            color: white !important;
            background-color: #0d6efd !important;
            font-family: monospace !important;
            font-size: 14px !important;
            height: 25px !important;
            vertical-align: middle !important;
            border-right: 1px solid #0d6efd !important;
            padding: 15px 20px !important;
            font-size: 12px;
            font-weight: bold;
        }

        .RadGrid_Metro .rgRow td, .RadGrid_Metro .rgAltRow td, .RadGrid_Metro .rgEditRow td, .RadGrid_Metro .rgFooter td {
            border-style: none !important;
            border-width: 0 0 0px 0px !important;
        }

        .RadGrid_Metro .rgHeader {
            font-weight: bold !important;
            color: white !important;
            font-size: 16px !important;
        }

        .RadGrid_Metro .rgMasterTable .rgSelectedCell, .RadGrid_Metro .rgSelectedRow {
            color: #fff !important;
            background: #9E9E9E !important;
        }

        .RadGrid_Metro .rgAltRow, .RadGrid_Metro .rgHoveredRow {
            background-color: White !important;
        }

        .RadGrid .rgClipCells .rgHeader, .RadGrid .rgClipCells .rgFilterRow > td, .RadGrid .rgClipCells .rgRow > td, .RadGrid .rgClipCells .rgAltRow > td, .RadGrid .rgClipCells .rgEditRow > td, .RadGrid .rgClipCells .rgFooter > td {
            overflow: hidden !important;
            vertical-align: middle !important;
            /*text-align: center !important;*/
            font-size: 14px !important;
            padding: 10px !important;
            font-family: monospace !important;
        }

        table#ctl00_ContentMaster_GridReport_ctl00 {
            font-weight: bold;
        }

        .RadGrid_Metro {
            border-color: #ffffff !important;
            border-color: #ffffff !important;
            padding: 15px;
            border-radius: 10px;
        }

        table.ctl00_ContentMaster_GridReport_ctl00_Header thead tr th {
            background: #0d6efd !important;
            text-align: center;
            padding: 15px 20px;
            border-right: 1px solid #2784F4 !important;
            font-size: 12px;
            font-weight: 500;
        }

        .table-wrap table {
            border-radius: 0px;
        }

        .TatExceed {
            background-color: #fce4ec !important;
        }


        .msgContainer {
            border-bottom: 2px dotted gray;
            background-color: #f1f1f1;
            border-radius: 5px 0px;
            padding: 10px;
            margin: 10px 0;
            font-family: monospace;
        }

            .msgContainer::after {
                content: "";
                clear: both;
                display: table;
            }


        .mitigation-right {
            float: right;
            color: gray;
            font-size: 11px;
            margin-right: 10px;
            font-weight: 600;
            color: white;
            background-color: #0a57c7;
            padding: 5px;
            text-decoration: underline;
        }

        .time-right {
            float: right;
            color: gray;
            font-weight: 12px;
            margin-right: 10px;
        }

        .msgUser {
            font-size: 15pt;
            font-weight: bold;
        }

        .table-wrap table th, .table-wrap table td {
            padding: 5px;
        }

        .dept-label {
            font-size: 16px;
            font-weight: 600;
            margin: 0;
        }

        .dept-wrapper {
            position: relative;
            width: 100%;
        }

        .dept-input {
            width: 100%;
            height: 50px !important;
            padding: 5px 15px 5px 15px !important;
            background: #fafafa;
            border: 1px solid #d5d5d5 !important;
            border-radius: 14px !important;
            font-size: 13px !important;
            outline: none !important;
            box-shadow: none !important;
        }

            .dept-input::placeholder {
                color: #555;
                opacity: 1;
            }


        /* =====================================
   DEPARTMENT INPUT WRAPPER
   ===================================== */

        .dept-input-wrapper {
            position: relative;
            width: 100%;
            max-width: 250px;
            flex-shrink: 1;
        }


        .dept-add-icon {
            position: absolute;
            right: 12px;
            top: 50%;
            transform: translateY(-50%);
            width: 32px;
            height: 32px;
            cursor: pointer;
            z-index: 5;
        }


        /* =====================================
   SEARCH SUGGESTION
   ===================================== */

        /* =========================================
   DEPARTMENT SEARCH SUGGESTION
   ========================================= */

        .dept-suggestion {
            position: absolute;
            top: 100%;
            left: 0;
            width: 100%;
            min-width: 500px;
            max-height: 290px;
            margin-top: 4px;
            padding: 4px 0;
            background: #ffffff;
            /*border: 1px solid #d5d5d5;
            border-radius: 8px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);*/
            overflow-y: auto;
            overflow-x: hidden;
            z-index: 99999;
            box-sizing: border-box;
        }

            .dept-suggestion table {
                width: 100% !important;
                margin: 0 !important;
                padding: 0 !important;
                border: none !important;
                border-collapse: collapse;
            }

                .dept-suggestion table tr {
                    background: #ffffff;
                    transition: background-color 0.15s ease;
                }


                    .dept-suggestion table tr:hover {
                        background-color: #f3f7fc;
                    }


                .dept-suggestion table td {
                    padding: 0 !important;
                    border: none !important;
                    vertical-align: top;
                    text-align: left;
                }


            .dept-suggestion span {
                display: flex !important;
                align-items: flex-start;
                width: 100%;
                box-sizing: border-box;
                padding: 8px 12px !important;
                font-family: Arial, sans-serif !important;
                font-size: 12px !important;
                font-weight: 500 !important;
                color: #1e467f !important;
                line-height: 1.45;
                cursor: pointer;
            }

            .dept-suggestion input[type="radio"] {
                flex: 0 0 17px;
                width: 14px;
                height: 14px;
                margin: 2px 10px 0 0 !important;
                padding: 0 !important;
                cursor: pointer;
            }


            .dept-suggestion label {
                flex: 1;
                min-width: 0;
                margin: 0 !important;
                padding: 0 !important;
                color: #1e467f !important;
                font-family: Arial, sans-serif !important;
                font-size: 12px !important;
                font-weight: 500 !important;
                line-height: 1.45;
                white-space: normal !important;
                word-break: normal !important;
                overflow-wrap: break-word !important;
                cursor: pointer;
            }



            .dept-suggestion::-webkit-scrollbar {
                width: 8px;
            }

            .dept-suggestion::-webkit-scrollbar-track {
                background: #f1f1f1;
                border-radius: 8px;
            }

            .dept-suggestion::-webkit-scrollbar-thumb {
                background: #999;
                border-radius: 8px;
            }

                .dept-suggestion::-webkit-scrollbar-thumb:hover {
                    background: #777;
                }


        .dept-main-container {
            display: flex;
            align-items: flex-start;
            gap: 15px;
            width: 100%;
            margin-left: 7%;
        }



        .selected-dept-container {
            width: 390px;
            min-width: 390px;
            height: 250px;
            overflow-y: auto;
            overflow-x: hidden;
            box-sizing: border-box;
            position: absolute;
            margin-top: 55px;
            z-index: 999;
        }


        .dept-selected-table {
            width: 100%;
            max-width: 100%;
            margin-top: 0;
            border-collapse: collapse;
            table-layout: fixed;
            background: #ffffff;
        }


            .dept-selected-table tr:first-child {
                height: 34px;
            }

        .dept-header {
            border: 1px solid #999;
            padding: 6px 8px;
            background: #ffffff;
            color: #244b88;
            font-size: 14px;
            font-weight: 500;
            text-align: center;
            vertical-align: middle;
        }


        .dept-selected-table .dept-header:first-child {
            width: 75%;
        }

        .dept-selected-table .dept-delete-header {
            width: 25%;
        }


        .dept-selected-table td {
            border: 1px solid #999;
            padding: 7px 8px;
            vertical-align: middle;
            background: #ffffff;
        }



        .dept-selected-table .dept-name {
            width: 75%;
            text-align: left;
            color: #244b88;
            font-size: 12px;
            font-weight: 400;
            line-height: 1.45;
            /* Wrap long department names */
            white-space: normal !important;
            word-break: normal !important;
            overflow-wrap: break-word !important;
        }


        .dept-selected-table .dept-delete {
            width: 25%;
            text-align: center;
            vertical-align: middle;
        }



        .dept-delete-icon {
            width: 30px;
            height: 30px;
            padding: 2px;
            cursor: pointer;
            vertical-align: middle;
            object-fit: contain;
        }

        #DivLocContent input[type="radio"] {
            margin-right: 8px !important;
            vertical-align: middle;
        }

        #DivLocContent label {
            display: inline;
            margin-left: 0 !important;
            padding-left: 0 !important;
            vertical-align: middle;
        }

        #colBuilding {
            position: relative;
            padding: 0 5px;
            margin: 0;
            align-self: flex-end;
        }

        #colSearchFilters {
            align-self: flex-end;
        }

        #colBuilding.report3-shift-up {
            margin-top: 0 !important;
        }

        #containerBuilding {
            position: relative;
            width: 100% !important;
            right: auto;
            transform: none;
        }

        #selBuildingNo {
            display: block;
            height: 50px;
            line-height: 1.2;
        }

            #selBuildingNo:focus {
                border-color: lightgrey !important;
            }

        .selected-dept-container {
            width: 100%;
            max-width: 390px;
            min-width: 0;
            position: absolute;
            margin-top: 55px;
            z-index: 999;
            height: auto;
            max-height: 250px;
        }

            .selected-dept-container table,
            .selected-dept-container img {
                pointer-events: auto;
            }

        .report3-shift-up {
            margin-top: -22px !important;
            transition: margin-top 0.2s ease;
        }

        .dept-label {
            margin-top: 20px;
        }


        #tblFilterWrap {
            margin-left: 0 !important;
            width: 100% !important;
        }

            #tblFilterWrap > tbody > tr > td > table {
                width: 100% !important;
            }

            #tblFilterWrap .filter-row {
                display: flex;
                flex-wrap: wrap;
                align-items: flex-end;
                gap: 12px 20px;
                margin: 10px 0 !important;
            }

                #tblFilterWrap .filter-row > [class*="col-"] {
                    flex: 0 0 auto;
                    width: auto;
                    max-width: 100%;
                    padding: 0;
                }

            #tblFilterWrap #DateFilter {
                flex-wrap: nowrap;
                align-items: center;
                margin: 10px;
            }

                #tblFilterWrap #DateFilter > [class*="col-"] {
                    width: auto;
                    flex: 0 0 auto;
                    padding: 0 8px;
                }

            #tblFilterWrap #divDWDateFilter {
                flex-wrap: nowrap;
                margin: 0;
            }

                #tblFilterWrap #divDWDateFilter > .col-md-4 {
                    width: auto;
                    flex: 0 0 auto;
                    padding: 0 10px;
                }

                #tblFilterWrap #divDWDateFilter .row {
                    flex-wrap: nowrap;
                    align-items: center;
                    margin: 0;
                }

                    #tblFilterWrap #divDWDateFilter .row > [class*="col-"] {
                        width: auto;
                        flex: 0 0 auto;
                        padding: 0;
                    }

                #tblFilterWrap #divDWDateFilter label {
                    margin: 0 0 0 8px !important;
                    white-space: nowrap;
                }

                #tblFilterWrap #divDWDateFilter .MultiPorter {
                    margin: 0;
                }

            #tblFilterWrap #containerSearchFrom .row {
                flex-wrap: nowrap;
                align-items: center;
                margin: 0;
            }

                #tblFilterWrap #containerSearchFrom .row > [class*="col-"] {
                    width: auto;
                    flex: 0 0 auto;
                    padding: 0 6px;
                }

        .dept-main-container {
            margin-left: 0 !important;
        }

        .dept-label {
            margin-top: 0 !important;
        }

        #divselRequestStatus {
            min-width: 200px;
        }

        #colBuilding {
            min-width: 200px;
        }

        #trCatOptions {
            position: static !important;
            margin-top: 0 !important;
        }

            #trCatOptions > td {
                text-align: left !important;
                padding: 10px 0 0 0 !important;
            }

            #trCatOptions table {
                margin-top: 0 !important;
                margin-left: 0 !important;
            }

        #tblFilterWrap #divChartType {
            min-width: 140px;
        }

        #tblFilterWrap #ChartType {
            width: 140px;
            min-width: 140px;
            height: 56px;
            padding-right: 30px;
        }

        #tblFilterWrap #colStatusDept {
            display: flex;
            flex-wrap: nowrap;
            align-items: flex-end;
            gap: 0;
        }

            #tblFilterWrap #colStatusDept > .row {
                margin: 0;
                flex: 0 0 auto;
                width: auto;
            }

        #tblFilterWrap #divselRequestStatus {
            width: 180px;
            min-width: 180px;
            padding: 0;
            margin-right: 30px;
        }

        #tblFilterWrap #selRequestStatus {
            height: 50px;
        }

        #tblFilterWrap #containerSearchFrom {
            margin-top: 0 !important;
        }

        #tblFilterWrap .filter-row {
            gap: 16px 30px;
        }

        #tblFilterWrap #colStatusDept {
            flex-direction: column;
            align-items: flex-start;
            gap: 15px;
        }

        #tblFilterWrap #divselRequestStatus {
            margin-right: 0;
        }

        #tblFilterWrap #containerSearchFrom .row {
            flex-wrap: nowrap;
            align-items: center;
        }

        #tblFilterWrap #divDWDateFilter {
            margin-top: 20px !important;
        }

            #tblFilterWrap #divDWDateFilter > .col-md-4 {
                padding: 0 20px 0 0;
            }

        #tblFilterWrap .building-search-wrap {
            display: flex;
            flex-wrap: nowrap;
            align-items: center;
            gap: 12px;
            margin-left: -10px;
        }

            #tblFilterWrap .building-search-wrap > [class*="col-"] {
                flex: 0 0 auto;
                width: auto;
                padding: 0;
                margin: 0;
            }

        #tblFilterWrap #colBuilding {
            min-width: 200px;
            margin: 0 !important;
        }

        #tblFilterWrap .filter-row {
            gap: 12px 18px;
        }

        #tblFilterWrap #colStatusDept {
            margin-right: 0;
        }

        .dept-input-wrapper {
            max-width: 210px;
        }

        #tblFilterWrap .filter-row.dw-layout {
            display: grid;
            grid-template-columns: auto auto auto auto auto;
            justify-content: start;
            align-items: center;
            column-gap: 30px;
            row-gap: 20px;
        }

            #tblFilterWrap .filter-row.dw-layout #colDates,
            #tblFilterWrap .filter-row.dw-layout #colStatusDept {
                display: contents !important;
            }

            #tblFilterWrap .filter-row.dw-layout #DateFilter {
                grid-row: 1;
                grid-column: 1;
            }

            #tblFilterWrap .filter-row.dw-layout #colStatusDept > .row:nth-child(1) {
                grid-row: 1;
                grid-column: 2;
                margin: 0;
            }

            #tblFilterWrap .filter-row.dw-layout #colBuildingSearch {
                grid-row: 1;
                grid-column: 3;
                margin-left: 0;
            }

            #tblFilterWrap .filter-row.dw-layout #tdRefresh {
                grid-row: 1;
                grid-column: 4;
            }

            #tblFilterWrap .filter-row.dw-layout #tdExport {
                grid-row: 1;
                grid-column: 5;
            }

            #tblFilterWrap .filter-row.dw-layout #divDWDateFilter {
                grid-row: 2;
                grid-column: 1;
                margin-top: 0 !important;
            }

            #tblFilterWrap .filter-row.dw-layout #colStatusDept > .row:nth-child(2) {
                grid-row: 2;
                grid-column: 2;
                margin: 0;
            }

            #tblFilterWrap .filter-row.dw-layout #colBuildingSearch {
                margin-left: -30px !important;
            }

        #tblFilterWrap #colBuildingSearch {
            margin-top: 15px !important;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .AuditGrid.RadGrid_Metro .rgHeader,
        .AuditGrid.RadGrid_Metro .rgHeader a {
            padding: 8px 10px !important;
            text-align: left !important;
        }

        .AuditGrid.RadGrid .rgClipCells .rgRow > td,
        .AuditGrid.RadGrid .rgClipCells .rgAltRow > td {
            padding: 8px 10px !important;
            text-align: left !important;
        }

        #tdPorterAudit > td {
            padding: 0 !important;
        }

        .row-search-porter-audit {
            display: flex !important;
            flex-wrap: wrap;
            align-items: center;
        }

        @media (min-width: 992px) {

            #tblFilterWrap .filter-row:not(.dw-layout) {
                flex-wrap: nowrap;
                gap: 12px 10px;
            }

                #tblFilterWrap .filter-row:not(.dw-layout) > [class*="col-"] {
                    flex: 0 0 auto;
                }

                #tblFilterWrap .filter-row:not(.dw-layout) #DateFilter {
                    margin: 10px 0;
                }

                    #tblFilterWrap .filter-row:not(.dw-layout) #DateFilter > [class*="col-"] {
                        padding: 0 4px;
                    }

                #tblFilterWrap .filter-row:not(.dw-layout) #ChartType {
                    width: 110px;
                    min-width: 110px;
                }

                #tblFilterWrap .filter-row:not(.dw-layout) #divChartType {
                    min-width: 170px;
                }

                #tblFilterWrap .filter-row:not(.dw-layout) .dept-input-wrapper {
                    max-width: 180px;
                }

                #tblFilterWrap .filter-row:not(.dw-layout) .building-search-wrap {
                    margin-left: 0;
                    gap: 8px;
                }

                #tblFilterWrap .filter-row:not(.dw-layout) #colBuilding {
                    min-width: 170px;
                }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <telerik:RadScriptManager ID="scriptMangager" runat="server"></telerik:RadScriptManager>
        <asp:HiddenField ID="HFCancelReqID" runat="server" ClientIDMode="Static" />
        <asp:HiddenField ID="HFERID" runat="server" ClientIDMode="Static" />

        <asp:HiddenField ID="HFERNO" runat="server" ClientIDMode="Static" />
        <asp:HiddenField ID="HFStatusID" runat="server" ClientIDMode="Static" />


        <asp:HiddenField ID="HFDWExportHeader" runat="server" ClientIDMode="Static" />

        <asp:HiddenField ID="HFDWSearchQuery" runat="server" ClientIDMode="Static" />
        <asp:HiddenField ID="HFDeptIDs" ClientIDMode="Static" runat="server" />
        <asp:HiddenField ID="HFDeptNames" ClientIDMode="Static" runat="server" />

        <div id="loader" class="loader-wrapper">
            <img src="../images/Traczo.svg" alt="Traczo">
        </div>
        <div class="main-wrapper">
            <div class="main-screen-wrap">
                <div class="main-screen-inner">

                    <!-- Left Panel -->

                    <div class="screen-left-panel">
                        <div class="screen-left-sticky">
                            <div>
                                <div class="traczo-logo">
                                    <a href="../Index/Index.aspx">
                                        <img src="../images/Traczo.svg" alt="Traczo">
                                    </a>
                                </div>
                                <div class="hospital-img">
                                    <img src="../images/hospital.jpg" alt="Hospital">
                                </div>
                                <div class="hospital-title">
                                    <h5>Welcome</h5>
                                    <h6>Sheikh Khalifa Medical City Ajman (SKMCA)</h6>
                                    <p>United Arab Emirates</p>
                                </div>
                                <br />
                                <div class="add-task-link" onclick="setNewTask();" style="display: none;">
                                    <a href="javascript:void(0)" data-bs-toggle="modal" data-bs-target="#addTask"
                                        class="btn btn-primary">
                                        <img src="../images/memo.png" alt="Add Task">
                                        Add task
                                    </a>
                                </div>
                                <br />
                                <div class="left-panel-menu">
                                    <ul>
                                        <li>
                                            <a href="../Index/Index.aspx">
                                                <span>
                                                    <img src="../images/home.png" alt="Home"></span> Home
                                            </a>
                                        </li>
                                        <li style="display: none">
                                            <a href="dashboard.html">
                                                <span>
                                                    <img src="../images/dashboard.png" alt="Dashboard"></span> Dashboard
                                            </a>
                                        </li>
                                        <li>
                                            <a href="#" onclick="redirectFloorwiseTrac()">
                                                <span>
                                                    <img src="../images/world-map.png" alt="Map"></span> Map
                                            </a>
                                        </li>

                                        <li>
                                            <a href="../Track/TrackNew.aspx">
                                                <span>
                                                    <img src="../images/doc.png" alt="Track"></span> Track
                                            </a>
                                        </li>
                                        <li class="current-menu-item">
                                            <a href="../Reports/Report.aspx">
                                                <span>
                                                    <img src="../images/clipboard.png" alt="Reports"></span> Reports
                                            </a>
                                        </li>
                                        <li>
                                            <a href="../Planner/Planner.aspx">
                                                <span>
                                                    <img src="../images/spiral-calendar.png" alt="Planner"></span> Planner
                                            </a>
                                        </li>

                                        <li>
                                            <a href="../Master/Category.aspx">
                                                <span>
                                                    <img src="../images/category-master.png" alt="Task Types"></span> Task Types
                                            </a>
                                        </li>
                                        <li>
                                            <a href="../Master/Porter.aspx">
                                                <span>
                                                    <img src="../images/porter-master.png" alt="Porter Master"></span> Porter Master
                                            </a>
                                        </li>

                                        <li>
                                            <a href="../Master/Users.aspx">
                                                <span>
                                                    <img src="../images/porter-master.png" alt="Location Master"></span> User Master
                                            </a>
                                        </li>
                                        <li>
                                            <a href="../Master/Locations.aspx">
                                                <span>
                                                    <img src="../images/location.png" alt="Location Master"></span> Location Master
                                            </a>
                                        </li>
                                        <%-- <li>
                                            <a href="../Master/PerformLogs.aspx">
                                                <span>
                                                    <img src="../images/priority.png" alt="Location Master"></span> P3rform Logs
                                            </a>
                                        </li>--%>

                                        <li>
                                            <a onclick="javascript:Bulk();" href="#">
                                                <span>
                                                    <img src="../images/upload-task.png" alt="Upload Tasks"></span> Upload Tasks
                                            </a>
                                        </li>

                                        <li>
                                            <a href="../Master/Roles.aspx">
                                                <span>
                                                    <img src="../images/UserRole.png" alt="Role Master"></span> Role Master
                                            </a>
                                        </li>
                                        <li>
                                            <a href="../Master/Group.aspx">
                                                <span>
                                                    <img src="../images/group-master.png" alt="Group Master"></span> Group Master
                                            </a>
                                        </li>
                                        <li>
                                            <a href="../Master/Remarks.aspx">
                                                <span>
                                                    <img src="../images/memo.png" alt="Group Master"></span> Remarks Master
                                            </a>
                                        </li>
                                    </ul>
                                </div>
                                <br />
                                <br />
                                <br />
                                <div>
                                    <div class="profile-link" onmouseover="HoverOpenSideBar()" onmouseout="OutOpenSideBar()" onclick="userLogout();">
                                        <div class="profile-img">
                                            <%--<img src="../images/User.png" class="ImgUser" alt="Profile">--%>
                                        </div>
                                        <div class="profile-designation">
                                            <h6><span id="spanUserName"></span>
                                                <br />
                                                <br />
                                                <span style="text-decoration: underline; font-size: 12px;">Log out</span></h6>
                                        </div>
                                        <a href="../login.aspx" class="stretched-link"></a>
                                        <img src="../images/User.png" class="ImgUser" onmouseover="HoverOpenSideBar()" alt="Profile" />


                                        <div class="DivPassword" id="DivPassword" style="display: none" align="left">
                                            <ul class='Pmenu'>
                                                <li><a onclick="ChangePassword();">Change Password </a></li>

                                            </ul>
                                        </div>
                                    </div>

                                </div>
                            </div>
                        </div>
                    </div>


                    <!-- /Left Panel -->

                    <!-- Right Panel -->
                    <div class="screen-right-panel">
                        <div class="section-head">
                            <div class="section-head-left">
                                <table>
                                    <tr>
                                        <td>
                                            <h5 style="color: #757575;">Reports</h5>
                                        </td>
                                        <td style="padding: 20px;">
                                            <table style="position: absolute; min-width: 1000px; margin-top: 5px;">
                                                <tr>

                                                    <td style="background-repeat: no-repeat; background-position: center;"
                                                        class="InnerReqIcon" valign="middle" align="center" id="Report7" onclick="selectReport('Report7','Cat'); return false;">
                                                        <p class="InnerReqText">
                                                            DATE-WISE
                                                        </p>
                                                    </td>
                                                    <td align="center" valign="middle" style="background-repeat: no-repeat; background-position: center; background-size: 65% 95%;"
                                                        class="InnerReqIcon  SelectReqIcon" id="Report1" onclick="selectReport('Report1','Cat'); return false;">
                                                        <p class="InnerReqText">
                                                            STATUS-WISE
                                                        </p>
                                                    </td>
                                                    <td style="background-repeat: no-repeat; background-position: center; background-size: 85% 100%; display: none"
                                                        class="InnerReqIcon" valign="middle" align="center" id="Report2" onclick="selectReport('Report2','Cat'); return false;">
                                                        <p class="InnerReqText">
                                                            CATEGORY-WISE
                                                        </p>
                                                    </td>
                                                    <td style="background-repeat: no-repeat; background-position: center;"
                                                        class="InnerReqIcon" valign="middle" align="center" id="Report3" onclick="selectReport('Report3','Cat'); return false;">
                                                        <p class="InnerReqText">
                                                            TIME-WISE
                                                        </p>
                                                    </td>
                                                    <td style="background-repeat: no-repeat; background-position: center;"
                                                        class="InnerReqIcon" valign="middle" align="center" id="Report4" onclick="selectReport('Report4','Cat'); return false;">
                                                        <p class="InnerReqText">
                                                            PORTER-WISE
                                                        </p>
                                                    </td>
                                                    <td style="border-radius: 0px 0px 0px 5px; background-repeat: no-repeat; background-position: center;"
                                                        class="InnerReqIcon" valign="middle" align="center" id="Report5" onclick="selectReport('Report5','Cat'); return false;">
                                                        <p class="InnerReqText">
                                                            OVERRUNS
                                                        </p>
                                                    </td>
                                                    <td style="background-repeat: no-repeat; background-position: center;"
                                                        class="InnerReqIcon" valign="middle" align="center" id="Report6" onclick="selectReport('Report6','Cat'); return false;">
                                                        <p class="InnerReqText">
                                                            RESOURCE
                                                            <br />
                                                            USAGE
                                                        </p>
                                                    </td>

                                                    <td style="background-repeat: no-repeat; background-position: center;"
                                                        class="InnerReqIcon" valign="middle" align="center" id="Report8" onclick="selectReport('Report8','Cat'); return false;">
                                                        <p class="InnerReqText">
                                                            KPI
                                                            <br />
                                                            REPORT
                                                        </p>
                                                    </td>

                                                    <td style="background-repeat: no-repeat; background-position: center;"
                                                        class="InnerReqIcon" valign="middle" align="center" id="Report9" onclick="selectReport('Report9','Cat'); return false;">
                                                        <p class="InnerReqText">
                                                            DEPARTMENT
                                                            <br />
                                                            WISE
                                                        </p>
                                                    </td>
                                                    <td style="background-repeat: no-repeat; background-position: center;"
                                                        class="InnerReqIcon" valign="middle" align="center" id="Report10" onclick="selectReport('Report10','Cat'); return false;">
                                                        <p class="InnerReqText">
                                                            PORTER
                                                           <br />
                                                            AUDIT
                                                        </p>
                                                    </td>
                                                </tr>
                                            </table>

                                        </td>
                                    </tr>
                                </table>

                            </div>
                            <div class="section-head-right d-flex align-items-center" style="visibility: hidden">

                                <div class="search-wrap shadow w-100">
                                    <div class="search-box">
                                        <form>
                                            <input type="search" maxlength="30" autocomplete="off" class="form-control">
                                            <input type="submit" value="Search" class="search-submit">
                                        </form>
                                    </div>
                                </div>
                            </div>
                        </div>


                        <div class="Report-master">
                            <div class="row">
                                <div class="col-sm-11">
                                    <div class="table-wrap" style="min-height: 800px;">

                                        <div class="table-responsive" id="tblReports" style="overflow-y: hidden">
                                            <table style='width: 100%;'>
                                                <tr>
                                                    <td align="center">
                                                        <div>
                                                            <table id="tblFilterWrap" style="margin-left: 0; width: 100%;">
                                                                <tr>
                                                                    <td>
                                                                        <asp:HiddenField ID="HFFrom" ClientIDMode="Static" runat="server" />
                                                                        <asp:HiddenField ID="HFTo" ClientIDMode="Static" runat="server" />
                                                                        <asp:HiddenField ID="RStatus" ClientIDMode="Static" runat="server" />
                                                                        <table cellpadding="10px" cellspacing="10px" style="width: 95%; color: white;">
                                                                            <tbody>

                                                                                <tr style="background-color: white; height: 50px;">
                                                                                    <td colspan="4">
                                                                                        <div class="row filter-row" style="margin: 10px 0px;">

                                                                                            <div class="col-md-5" id="colDates">
                                                                                                <div class="row" id="DateFilter">
                                                                                                    <div class="col-md-5">
                                                                                                        <input type="date" id="txtfromdate" style="text-align: center; background: none; outline: none; color: #757575; padding: 4px; border: 1px solid #ddd6d6; font-weight: bold;"
                                                                                                            clientidmode="Static" required />
                                                                                                    </div>
                                                                                                    <div class="col-md-2" align="center">

                                                                                                        <label style="color: #757575; font-weight: bold">-to-</label>
                                                                                                    </div>
                                                                                                    <div class="col-md-5">

                                                                                                        <input type="date" id="txttodate" style="text-align: center; background: none; outline: none; color: #757575; padding: 4px; border: 1px solid #ddd6d6; font-weight: bold;"
                                                                                                            clientidmode="Static" required />
                                                                                                    </div>

                                                                                                </div>
                                                                                                <div class="row" id="divDWDateFilter">

                                                                                                    <div class="col-md-4">
                                                                                                        <div class="row">
                                                                                                            <div class="col-md-2">
                                                                                                                <img src="../images/CNoCheck.png" onclick="setRCheckbyIDDW('chkThisMonth','chkLastMonth','chkThisYear');GetReport(); return false;" width="20px" id="chkThisMonth" class="MultiPorter">
                                                                                                            </div>
                                                                                                            <div class="col-md-10">
                                                                                                                <label style="font-size: 14px; margin: 15px; cursor: pointer" onclick="setRCheckbyIDDW('chkThisMonth','chkLastMonth','chkThisYear');GetReport(); return false;">
                                                                                                                    THIS MONTH
                                                                                                                </label>
                                                                                                            </div>

                                                                                                        </div>
                                                                                                    </div>

                                                                                                    <div class="col-md-4">
                                                                                                        <div class="row">
                                                                                                            <div class="col-md-2">
                                                                                                                <img src="../images/CNoCheck.png" onclick="setRCheckbyIDDW('chkLastMonth','chkThisMonth','chkThisYear');GetReport(); return false;" width="20px" id="chkLastMonth" class="MultiPorter">
                                                                                                            </div>
                                                                                                            <div class="col-md-10">
                                                                                                                <label style="font-size: 14px; margin: 15px; cursor: pointer" onclick="setRCheckbyIDDW('chkLastMonth','chkThisMonth','chkThisYear');GetReport(); return false;">
                                                                                                                    LAST MONTH
                                                                                                                </label>
                                                                                                            </div>

                                                                                                        </div>
                                                                                                    </div>

                                                                                                    <div class="col-md-4">
                                                                                                        <div class="row">
                                                                                                            <div class="col-md-2">
                                                                                                                <img src="../images/CNoCheck.png" onclick="setRCheckbyIDDW('chkThisYear','chkThisMonth','chkLastMonth');GetReport(); return false;" width="20px" id="chkThisYear" class="MultiPorter">
                                                                                                            </div>
                                                                                                            <div class="col-md-10">
                                                                                                                <label style="font-size: 14px; margin: 15px; cursor: pointer" onclick="setRCheckbyIDDW('chkThisYear','chkThisMonth','chkLastMonth');GetReport(); return false;">
                                                                                                                    THIS YEAR
                                                                                                                </label>
                                                                                                            </div>

                                                                                                        </div>
                                                                                                    </div>
                                                                                                </div>
                                                                                                <%-- <div class="row">
                                                                                                        <div class="col-md-2">
                                                                                                            <img src="../images/CNoCheck.png" onclick="setRCheckbyID('chkLastMonth','chkThisMonth');GetReport(); return false;" width="20px" id="chkLastMonth" class="MultiPorter">
                                                                                                        </div>
                                                                                                        <div class="col-md-10">
                                                                                                            <label style="font-size: 14px; margin-left: 10px; cursor: pointer" onclick="setRCheckbyID('chkLastMonth','chkThisMonth');GetReport(); return false;">
                                                                                                                LAST MONTH
                                                                                                            </label>
                                                                                                        </div>

                                                                                                    </div>

                                                                                                    <div class="row">
                                                                                                        <div class="col-md-2">
                                                                                                            <img src="../images/CNoCheck.png" onclick="setRCheckbyID('chkThisMonth','chkLastMonth');GetReport(); return false;" width="20px" id="chkThisMonth" class="MultiPorter">
                                                                                                        </div>
                                                                                                        <div class="col-md-10">
                                                                                                            <label style="font-size: 14px; margin-left: 10px; cursor: pointer" onclick="setRCheckbyID('chkThisMonth','chkLastMonth');GetReport(); return false;">
                                                                                                                THIS MONTH
                                                                                                            </label>
                                                                                                        </div>

                                                                                                    </div>--%>
                                                                                            </div>



                                                                                            <div class="col-md-2" id="divChartType">

                                                                                                <select id='ChartType' name="selectFloor" class="form-control search_test"
                                                                                                    onchange='GetReport();return false;'>
                                                                                                    <option value='bar2d'>bar</option>
                                                                                                    <option value='line'>line</option>
                                                                                                    <option value='doughnut3d'>doughnut</option>
                                                                                                    <option value='pie3d'>pie</option>
                                                                                                </select>

                                                                                            </div>

                                                                                            <div class="col-md-2" id="colStatusDept">
                                                                                                <div class="row">

                                                                                                    <div class="col-md-12" id="divselRequestStatus" style="display: none">
                                                                                                        <select id='selRequestStatus' name="selectFloor" class="form-control search_test"
                                                                                                            onchange='BindDateGrid();return false;'>
                                                                                                            <option value='0'>Raised</option>
                                                                                                            <option value='6'>Completed</option>
                                                                                                            <option value='7'>Cancelled</option>
                                                                                                        </select>
                                                                                                    </div>
                                                                                                </div>
                                                                                                <div class="row">
                                                                                                    <div class="col-md-12" id="containerSearchFrom" style="margin-top: 5px;">

                                                                                                        <div class="row">

                                                                                                            <!-- Label -->
                                                                                                            <div class="col-md-2">
                                                                                                                <label class="dept-label">
                                                                                                                    Grp.
                                                                                                                </label>
                                                                                                            </div>

                                                                                                            <!-- Department area -->
                                                                                                            <div class="col-md-10">

                                                                                                                <div class="dept-main-container">

                                                                                                                    <!-- Department textbox -->
                                                                                                                    <div class="dept-input-wrapper">

                                                                                                                        <input type="text"
                                                                                                                            id="txtDeptLocation"
                                                                                                                            name="txtLocation"
                                                                                                                            autocomplete="off"
                                                                                                                            autocorrect="off"
                                                                                                                            autocapitalize="off"
                                                                                                                            spellcheck="false"
                                                                                                                            class="dept-input"
                                                                                                                            placeholder="-- Select --"
                                                                                                                            onkeyup="OnchangeDeptDW('DivLocContent');" />

                                                                                                                        <!-- Search result -->
                                                                                                                        <div id="DivLocContent"
                                                                                                                            class="dept-suggestion">
                                                                                                                        </div>

                                                                                                                    </div>


                                                                                                                    <!-- Selected department list -->
                                                                                                                    <div id="divLocation"
                                                                                                                        class="selected-dept-container">
                                                                                                                    </div>

                                                                                                                </div>

                                                                                                            </div>

                                                                                                        </div>

                                                                                                    </div>
                                                                                                </div>
                                                                                                <div class="row" style="display: none;">
                                                                                                    <div class="col-md-4">
                                                                                                        <div class="row">
                                                                                                            <div class="col-md-2">
                                                                                                                <img src="../images/CNoCheck.png" onclick="setHaywoodRSUH('chkRSUH','chkHaywood');GetReport(); return false;" width="20px" id="chkRSUH" class="MultiPorter" style="cursor: pointer; margin-left: -5px;">
                                                                                                            </div>
                                                                                                            <div class="col-md-8">
                                                                                                                <%--<img src="images/Hospital.png" alt="RSUH">--%>
                                                                                                                <label style="font-size: 14px; margin: 15px; cursor: pointer; margin-left: 5px;" onclick="setHaywoodRSUH('chkRSUH','chkHaywood');GetReport(); return false;">
                                                                                                                    RSUH
                                                                                                                </label>
                                                                                                            </div>

                                                                                                        </div>
                                                                                                    </div>
                                                                                                    <div class="col-md-8">
                                                                                                        <div class="row">
                                                                                                            <div class="col-md-2">
                                                                                                                <img src="../images/CNoCheck.png" onclick="setHaywoodRSUH('chkHaywood','chkRSUH');GetReport(); return false;" width="20px" id="chkHaywood" class="MultiPorter" style="cursor: pointer; margin-left: 0px;">
                                                                                                            </div>
                                                                                                            <div class="col-md-10">
                                                                                                                <label style="font-size: 14px; margin: 15px; cursor: pointer; margin-left: 5px;" onclick="setHaywoodRSUH('chkHaywood','chkRSUH');GetReport(); return false;">
                                                                                                                    Haywood
                                                                                                                </label>
                                                                                                            </div>

                                                                                                        </div>
                                                                                                    </div>
                                                                                                </div>

                                                                                            </div>
                                                                                            <div class="col-md-3 building-search-wrap" id="colBuildingSearch">
                                                                                                <div class="col-md-10" id="colBuilding">
                                                                                                    <div id="containerBuilding" style="width: 100%;">
                                                                                                        <input type="hidden" id="selBuildingNo" value="1" />
                                                                                                        <table style="border: 2px solid #E3F2FD; background-color: #2870ff; color: white !important; font-weight: bold; border-radius: 8px; height: 50px; width: 100%;">
                                                                                                            <tr>
                                                                                                                <td style="padding-left: 15px; vertical-align: middle;">
                                                                                                                    <label style="color: white !important; font-weight: bold; font-size: 16px; margin: 0;">Masfut</label>
                                                                                                                </td>
                                                                                                                <td style="padding-left: 10px; padding-right: 15px; vertical-align: middle; text-align: right;">
                                                                                                                    <label class="switch" style="margin: 0; display: block;">
                                                                                                                        <input type="checkbox" id="chkBuildingToggle" onchange="onBuildingToggleChange()">
                                                                                                                        <span class="slider1 round"></span>
                                                                                                                    </label>
                                                                                                                </td>
                                                                                                            </tr>
                                                                                                        </table>
                                                                                                    </div>
                                                                                                </div>
                                                                                                <div class="col-md-2" style="padding-left: 0;">
                                                                                                    <asp:ImageButton ID="BBtnSearch" runat="server" ImageUrl="~/Reports/Images/search.PNG"
                                                                                                        OnClientClick="GetReport(); return false;" Style="height: 50px;" />
                                                                                                </div>
                                                                                            </div>
                                                                                            <div class="col-md-1" id="tdRefresh" style="display: none">
                                                                                                <a href="#" class="btn btn-primary w-100" onclick='RefreshDW(); return false;' style="height: 55px;">
                                                                                                    <img src="../images/refresh.png" alt="Refresh">
                                                                                                    Refresh
                                                                                                </a>
                                                                                            </div>

                                                                                            <div class="col-md-1" id="divKPIExport">
                                                                                                <div class="row">
                                                                                                    <div id="kpiExport" onclick="KPIExport();return false;" align="center" class="Category col-md-4"
                                                                                                        style="width: 50px; height: 50px; margin-left: -20px">
                                                                                                        <img src="Images/Exports.PNG" style="width: 40px; height: 40px;">
                                                                                                        <div class="categoryOverlay">
                                                                                                            <div class="categoryText">
                                                                                                                KPI REPORT
                                                                                                            </div>
                                                                                                        </div>
                                                                                                    </div>
                                                                                                    <div id="ShiftExport" onclick="ExportAttendance();return false;" align="center" class="Category col-md-4"
                                                                                                        style="width: 50px; height: 50px; margin-left: 10px">
                                                                                                        <img src="Images/Exports.PNG" style="width: 40px; height: 40px;">
                                                                                                        <div class="categoryOverlay">
                                                                                                            <div class="categoryText">
                                                                                                                PORTER SHIFTS
                                                                                                            </div>
                                                                                                        </div>
                                                                                                    </div>

                                                                                                    <div id="BreaksExport" onclick="ExportBreaks();return false;" align="center" class="Category col-md-4"
                                                                                                        style="width: 50px; height: 50px; margin-left: 10px">
                                                                                                        <img src="Images/Exports.PNG" style="width: 40px; height: 40px;">
                                                                                                        <div class="categoryOverlay">
                                                                                                            <div class="categoryText">
                                                                                                                PORTER BREAKS
                                                                                                            </div>
                                                                                                        </div>
                                                                                                    </div>
                                                                                                </div>
                                                                                            </div>
                                                                                            <div class="col-md-1" id="tdExport" style="display: none">

                                                                                                <asp:LinkButton ID="ExportDatewise" runat="server" class="GridHeader" OnClientClick="return DatValidate();"
                                                                                                    OnClick="Export_Datewise">
                                                                                                    <img src="../images/Exports.PNG" style="max-width:40px">
                                                                                                </asp:LinkButton>

                                                                                            </div>

                                                                                            <div class="col-md-1" id="tdDeptExport" style="display: none">
                                                                                                <a href="#" onclick="ExportDeptReport(); return false;" title="Export to Excel">
                                                                                                    <img src="../images/Exports.PNG" alt="Export" style="max-width: 40px">
                                                                                                </a>
                                                                                            </div>

                                                                                            <div class="col-md-3" id="divPorterAuditSearch" style="display: none;">
                                                                                                <input type="text" id="txtPorterAuditSearch" maxlength="50" autocomplete="off"
                                                                                                    placeholder="Search Porter Name..."
                                                                                                    class="form-control"
                                                                                                    style="height: 55px; font-weight: bold; color: #757575;"
                                                                                                    oninput="PorterAuditSearchDelayed();"
                                                                                                    onkeypress="if(event.key === 'Enter') { PorterAuditSearch(); return false; }" />
                                                                                            </div>

                                                                                            <div class="col-md-1" id="tdPorterAuditExport" style="display: none">
                                                                                                <a href="#" onclick="ExportPorterAudit(); return false;" title="Export">
                                                                                                    <img src="../images/Exports.PNG" style="max-width: 40px" alt="Export">
                                                                                                </a>
                                                                                            </div>
                                                                                        </div>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr id="trDatewiseFilters" style="display: none;">
                                                                                    <td colspan="4">
                                                                                        <div class="row" style="margin-left: -127px;">

                                                                                            <div class="col-md-3">
                                                                                                <fieldset style="height: 195px;">
                                                                                                    <legend style="margin: -25px 0px 25px 15px">Task Filters</legend>


                                                                                                    <div class="row">

                                                                                                        <div class="col-md-12">
                                                                                                            <select name="selectFloor" id="search_TaskFields" tabindex="1" class="form-control search_test" onchange="OnchangeFilter('search_TaskFields','txtSearchTask');return false;">
                                                                                                                <option value="R.REQUESTID" selected>REQ #</option>
                                                                                                                <option value="REQUESTORNAME">Requested By</option>
                                                                                                                <option value="CATEGORYNAME_LONG#CategoryName">Task Type</option>
                                                                                                                <option value="L.ZONENAME">From Location</option>
                                                                                                                <option value="D.ZONENAME">To Location</option>
                                                                                                                <option value="CONTACTNO">Contact No</option>
                                                                                                                <option value="PM.USERNAME">Porter Name</option>
                                                                                                                <option value="REMARKS">Cancel Remarks</option>
                                                                                                            </select>
                                                                                                            <div class="search-wrap w-100">
                                                                                                                <div class="search-box">
                                                                                                                    <form>
                                                                                                                        <input type="search" maxlength="30" autocomplete="off" id="txtSearchTask" class="form-control" style="height: 60px !important;" placeholder="Enter Here">
                                                                                                                        <%--<textarea name="txtSearchTask" rows="1" class="form-control" placeholder="Enter Here" id="txtSearchTask" style="margin-top: 15px;"></textarea>--%>
                                                                                                                        <input type="submit" value="Search" class="search-submit" onclick="GetReport(); return false;">
                                                                                                                    </form>
                                                                                                                </div>
                                                                                                            </div>

                                                                                                        </div>
                                                                                                        <div class="col-md-12">
                                                                                                        </div>
                                                                                                    </div>
                                                                                                </fieldset>

                                                                                            </div>
                                                                                            <div class="col-md-3" style="display: none">

                                                                                                <fieldset style="height: 195px;">
                                                                                                    <legend style="margin: -25px 0px 25px 15px; width: 200px;">Patient/Notes Filters</legend>
                                                                                                    <div class="row">

                                                                                                        <div class="col-md-12">
                                                                                                            <select name="selectFloor" id="search_PatientRemarks" class="form-control search_test" onchange="OnchangeFilter('search_PatientRemarks','txtSearchPatient');return false;">
                                                                                                                <option value="PATIENTNAME" selected>Name/DOB/Bed No.</option>
                                                                                                                <option value="[dbo].[FN_GETCOMPLTEREMARK] (R.REQUESTID)">Task Notes</option>
                                                                                                                <option value="PORTERREMARKS">Porter Remarks</option>
                                                                                                                <option value="REMARKS">Cancel Remarks</option>
                                                                                                                <option value="REQUESTDESKREMARKS">Request Desk Remarks</option>
                                                                                                            </select>
                                                                                                            <div class="search-wrap w-100">
                                                                                                                <div class="search-box">
                                                                                                                    <form>
                                                                                                                        <input type="search" maxlength="30" autocomplete="off" id="txtSearchPatient" class="form-control" style="height: 60px !important;" placeholder="Enter Here">
                                                                                                                        <input type="submit" value="Search" class="search-submit" onclick="GetReport(); return false;">
                                                                                                                    </form>
                                                                                                                </div>
                                                                                                            </div>


                                                                                                        </div>
                                                                                                        <div class="col-md-12">
                                                                                                        </div>
                                                                                                    </div>
                                                                                                </fieldset>
                                                                                            </div>

                                                                                            <div class="col-md-5">

                                                                                                <fieldset style="display: none">
                                                                                                    <legend style="margin: -25px 0px 25px 15px; width: 230px;">Task Actioning Fields</legend>
                                                                                                    <div class="row">
                                                                                                        <div class="col-md-4">
                                                                                                            <div class="row">
                                                                                                                <div class="col-md-2">
                                                                                                                    <img src="../images/CNoCheck.png" onclick="setRCheckbyID('chkADF','chkADP');GetReport(); return false;" width="20px" id="chkADF" class="MultiPorter">
                                                                                                                </div>
                                                                                                                <div class="col-md-10">
                                                                                                                    <label style="font-size: 14px; margin-left: 10px; cursor: pointer" onclick="setRCheckbyID('chkADF','chkADP');GetReport(); return false;">
                                                                                                                        Allocation  Duration
                                                                                                                        <br />
                                                                                                                        Failed</label>
                                                                                                                </div>
                                                                                                            </div>

                                                                                                        </div>
                                                                                                        <div class="col-md-4">
                                                                                                            <div class="row">
                                                                                                                <div class="col-md-2">
                                                                                                                    <img src="../images/CNoCheck.png" onclick="setRCheckbyID('chkRDF','chkRDP');GetReport(); return false;" width="20px" id="chkRDF" class="MultiPorter">
                                                                                                                </div>
                                                                                                                <div class="col-md-10">
                                                                                                                    <label style="font-size: 14px; margin-left: 10px; cursor: pointer" onclick="setRCheckbyID('chkRDF','chkRDP');GetReport(); return false;">
                                                                                                                        Response Duration<br />
                                                                                                                        Failed</label>
                                                                                                                </div>
                                                                                                            </div>


                                                                                                        </div>
                                                                                                        <div class="col-md-4">
                                                                                                            <div class="row">
                                                                                                                <div class="col-md-2">
                                                                                                                    <img src="../images/CNoCheck.png" onclick="setRCheckbyID('chkCDF','chkCDP');GetReport(); return false;" width="20px" id="chkCDF" class="MultiPorter">
                                                                                                                </div>
                                                                                                                <div class="col-md-10">
                                                                                                                    <label style="font-size: 14px; margin-left: 10px; cursor: pointer" onclick="setRCheckbyID('chkCDF','chkCDP');GetReport(); return false;">
                                                                                                                        Completion Duration
                                                                                                                        <br />
                                                                                                                        Failed</label>
                                                                                                                </div>
                                                                                                            </div>


                                                                                                        </div>
                                                                                                    </div>
                                                                                                    <div class="row">
                                                                                                        <div class="col-md-4">
                                                                                                            <div class="row">
                                                                                                                <div class="col-md-2">
                                                                                                                    <img src="../images/CNoCheck.png" onclick="setRCheckbyID('chkADP','chkADF');GetReport(); return false;" width="20px" id="chkADP" class="MultiPorter">
                                                                                                                </div>
                                                                                                                <div class="col-md-10">
                                                                                                                    <label style="font-size: 14px; margin-left: 10px; cursor: pointer" onclick="setRCheckbyID('chkADP','chkADF');GetReport(); return false;">
                                                                                                                        Allocation Duration
                                                                                                                        <br />
                                                                                                                        Passed</label>
                                                                                                                </div>
                                                                                                            </div>


                                                                                                        </div>
                                                                                                        <div class="col-md-4">
                                                                                                            <div class="row">
                                                                                                                <div class="col-md-2">
                                                                                                                    <img src="../images/CNoCheck.png" onclick="setRCheckbyID('chkRDP','chkRDF');GetReport(); return false;" width="20px" id="chkRDP" class="MultiPorter">
                                                                                                                </div>
                                                                                                                <div class="col-md-10">
                                                                                                                    <label style="font-size: 14px; margin-left: 10px; cursor: pointer" onclick="setRCheckbyID('chkRDP','chkRDF');GetReport(); return false;">
                                                                                                                        Response Duration
                                                                                                                        <br />
                                                                                                                        Passed</label>
                                                                                                                </div>

                                                                                                            </div>
                                                                                                        </div>
                                                                                                        <div class="col-md-4">
                                                                                                            <div class="row">
                                                                                                                <div class="col-md-2">
                                                                                                                    <img src="../images/CNoCheck.png" onclick="setRCheckbyID('chkCDP','chkCDF');GetReport(); return false;" width="20px" id="chkCDP" class="MultiPorter">
                                                                                                                </div>
                                                                                                                <div class="col-md-10">
                                                                                                                    <label style="font-size: 14px; margin-left: 10px; cursor: pointer" onclick="setRCheckbyID('chkCDP','chkCDF');GetReport(); return false;">
                                                                                                                        Completion Duration
                                                                                                                            <br />
                                                                                                                        Passed</label>
                                                                                                                </div>
                                                                                                            </div>

                                                                                                        </div>
                                                                                                    </div>
                                                                                                    <div class="row">
                                                                                                        <div class="col-md-4">
                                                                                                            <div class="row">
                                                                                                                <div class="col-md-2">
                                                                                                                    <img src="../images/CNoCheck.png" onclick="setRCheckbyID('chkMitigated','chkNotMitigated');GetReport(); return false;" width="20px" id="chkMitigated" class="MultiPorter">
                                                                                                                </div>
                                                                                                                <div class="col-md-10">
                                                                                                                    <label style="font-size: 14px; margin-left: 10px; padding-top: 15px; cursor: pointer;" onclick="setRCheckbyID('chkMitigated','chkNotMitigated');GetReport(); return false;">Mitigated</label>
                                                                                                                </div>
                                                                                                            </div>

                                                                                                        </div>
                                                                                                        <div class="col-md-4">
                                                                                                            <div class="row">
                                                                                                                <div class="col-md-2">
                                                                                                                    <img src="../images/CNoCheck.png" onclick="setRCheckbyID('chkNotMitigated','chkMitigated');GetReport(); return false;" width="20px" id="chkNotMitigated" class="MultiPorter">
                                                                                                                </div>
                                                                                                                <div class="col-md-10">
                                                                                                                    <label style="font-size: 14px; margin-left: 10px; padding-top: 15px; cursor: pointer;" onclick="setRCheckbyID('chkNotMitigated','chkMitigated');GetReport(); return false;">Not Mitigated</label>
                                                                                                                </div>
                                                                                                            </div>

                                                                                                        </div>
                                                                                                    </div>
                                                                                                </fieldset>
                                                                                            </div>
                                                                                        </div>
                                                                                        <div class="row" style="display: none">
                                                                                            <div class="col-md-5">
                                                                                                <div class="row">
                                                                                                    <div class="col-md-3" align="center" style="padding-top: 17px;">
                                                                                                        <img src="../images/NoMCheck.jpg" id="chkMitigationIcon" style="width: 20px; cursor: pointer;" onclick="setCheckbyID('chkMitigationIcon');GetReport(); return false;">
                                                                                                    </div>
                                                                                                    <div class="col-md-9 mb-3" align="center" style="margin-top: 10px; margin-bottom: 3px !important;">
                                                                                                        <label style="font-weight: 600; text-decoration: underline; cursor: pointer; padding: 5px;"
                                                                                                            onclick="setCheckbyID('chkMitigationIcon');GetReport(); return false;">
                                                                                                            With Mitigation notes
                                                                                                        </label>
                                                                                                    </div>
                                                                                                </div>
                                                                                            </div>
                                                                                            <div class="col-md-1"></div>
                                                                                            <div class="col-md-3">
                                                                                                <div class="row">
                                                                                                    <div class="col-md-3" align="center" style="padding-top: 17px;">
                                                                                                        <img src="../images/NoMCheck.jpg" id="chkKPIFailed" style="width: 20px; cursor: pointer;" onclick="setCheck(this);GetReport(); return false;">
                                                                                                    </div>
                                                                                                    <div class="col-md-9 mb-3" align="center" style="margin-top: 10px; margin-bottom: 3px !important;">
                                                                                                        <label style="font-weight: 600; text-decoration: underline; cursor: pointer; padding: 5px;"
                                                                                                            onclick="setCheckbyID('chkKPIFailed');GetReport(); return false;">
                                                                                                            KPI Failed
                                                                                                        </label>
                                                                                                    </div>
                                                                                                </div>
                                                                                            </div>
                                                                                            <div class="col-md-2"></div>
                                                                                        </div>
                                                                                    </td>
                                                                                    <td colspan="2"></td>
                                                                                </tr>
                                                                        </table>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </div>
                                                    </td>
                                                </tr>
                                                <tr style="padding-top: 30px; vertical-align: top;">
                                                    <td align="center" style="padding-top: 10px;">
                                                        <div align="center">
                                                            <table cellpadding="5" cellspacing="5" width="100%">
                                                                <tr id="trCatOptions" style="position: absolute; margin-top: -56px;">

                                                                    <td colspan='2' align="center" style="z-index: 1000; padding: 5px 0px 5px 0px; border-top: none; border-radius: 5px;">
                                                                        <table width='700px' style="border-collapse: separate; display: none; margin-top: 20px;" id="tblCatOptions">
                                                                            <tr>
                                                                                <td class="ChartOption" id="Option1" onclick="selectOption('Option1','Cat'); return false;">
                                                                                    <span>COUNT</span>
                                                                                </td>
                                                                                <td class="ChartOption" id="Option2" onclick="selectOption('Option2','Cat'); return false;">
                                                                                    <span>REQ - ASSIGN
                                                                                    <br />
                                                                                        (AVG-TIME)</span>
                                                                                </td>
                                                                                <td class="ChartOption" id="Option3" onclick="selectOption('Option3','Cat'); return false;">
                                                                                    <span>ASSIGN - START<br />
                                                                                        (AVG-TIME) </span>
                                                                                </td>
                                                                                <td class="ChartOption" id="Option4" onclick="selectOption('Option4','Cat'); return false;">
                                                                                    <span>START- END
                                                                                    <br />
                                                                                        AVG-TIME)</span>
                                                                                </td>
                                                                                <td class="ChartOption" id="Option5" onclick="selectOption('Option5','Cat'); return false;">
                                                                                    <span>REQUEST - END<br />
                                                                                        (AVG-TIME)</span>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                        <table width='700px' style="border-collapse: separate; margin-top: 20px; margin-left: -20px; display: none;" id="tblTimeOptions">
                                                                            <tr>
                                                                                <td class="ChartOption" id="TOption1" onclick="selectOption('TOption1','Time'); return false;">
                                                                                    <span>PEAK HOUR</span>
                                                                                </td>
                                                                                <td class="ChartOption" id="TOption2" onclick="selectOption('TOption2','Time'); return false;">
                                                                                    <span>REQ - ASSIGN
                                                                                    <br />
                                                                                        (AVG-TIME)</span>
                                                                                </td>
                                                                                <td class="ChartOption" id="TOption3" onclick="selectOption('TOption3','Time'); return false;">
                                                                                    <span>ASSIGN - START<br />
                                                                                        (AVG-TIME) </span>
                                                                                </td>
                                                                                <td style="vertical-align: middle; width: 160px">
                                                                                    <table cellspacing='5' cellpadding='5' style="color: #757575; width: 150px; font-family: monospace; font-weight: bold; position: absolute; margin-top: -20px">
                                                                                        <tr>
                                                                                            <td>
                                                                                                <span>CATEGORY </span>
                                                                                            </td>
                                                                                            <td valign="middle" style="vertical-align: middle">
                                                                                                <select id='DrpCategory' style="width: 120px; height: 30px; font-family: monospace; background-color: #ffffff; color: #757575; border: 1px solid #ded6d6; border-radius: 5px; padding: 5px; font-weight: bold;"
                                                                                                    onchange='GetReport();return false;'>
                                                                                                </select>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                        <table width='700px' style="border-collapse: separate; margin-top: 20px; margin-left: -20px; display: none;" id="tblPorterOptions">
                                                                            <tr>
                                                                                <td class="ChartOption" id="POption1" onclick="selectOption('POption1','Porter'); return false;">
                                                                                    <span>PEAK HOUR</span>
                                                                                </td>
                                                                                <td class="ChartOption" id="POption2" onclick="selectOption('POption2','Porter'); return false;">
                                                                                    <span>PERFORMANCE
                                                                                    <br />
                                                                                        (SLOT-WISE)</span>
                                                                                </td>
                                                                                <td class="ChartOption" id="POption3" onclick="selectOption('POption3','Porter'); return false;">
                                                                                    <span>CATEGORY-WISE</span>
                                                                                </td>
                                                                                <td class="ChartOption" id="POption4" onclick="selectOption('POption4','Porter'); return false;">
                                                                                    <span>PERFORMANCE<br />
                                                                                        (CATEGORY-WISE) </span>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                        <table width='300px' style="border-collapse: separate; margin-left: -20px; display: none;" id="tblOROptions">
                                                                            <tr>
                                                                                <td class="ChartOption" id="OROption1" onclick="selectOption('OROption1','OR'); return false;">
                                                                                    <span>RESPONSE
                                                                                        <br />
                                                                                        OVERRUN</span>
                                                                                </td>
                                                                                <td class="ChartOption" id="OROption2" onclick="selectOption('OROption2','OR'); return false;">
                                                                                    <span>DURATION
                                                                                    <br />
                                                                                        OVERRUN</span>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </td>
                                                                </tr>
                                                                <tr id="ChartDept">
                                                                    <td valign="top" id="tdGridPorter" style="display: none">
                                                                        <div id="DivPorter" style="min-width: 440px; display: inline-block; margin-top: 20px;">
                                                                            <telerik:RadGrid ID="GridPorter" runat="server" AllowSorting="false" AutoGenerateColumns="false"
                                                                                Style="height: 390px; width: 440px; background-color: #ffffff;" Skin="Metro">
                                                                                <HeaderStyle HorizontalAlign="Center" />
                                                                                <ItemStyle CssClass="ReportFont" HorizontalAlign="Center" />
                                                                                <AlternatingItemStyle CssClass="ReportFont" HorizontalAlign="Center" />
                                                                                <ClientSettings EnableRowHoverStyle="true">
                                                                                    <Selecting AllowRowSelect="true" />
                                                                                    <ClientEvents OnRowClick="RowSelecting" />
                                                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="380"></Scrolling>
                                                                                </ClientSettings>
                                                                                <MasterTableView ClientDataKeyNames="ID,PORTERNAME,COUNT,EMPLOYEEID" NoMasterRecordsText="Please wait..">
                                                                                    <Columns>
                                                                                        <telerik:GridBoundColumn UniqueName="PORTERNAME" HeaderText="PORTER NAME" DataField="PORTERNAME">
                                                                                            <HeaderStyle HorizontalAlign="Center" Width="200px" Font-Bold="true" />
                                                                                        </telerik:GridBoundColumn>

                                                                                        <telerik:GridBoundColumn UniqueName="COUNT" HeaderText="REQUEST COUNT" DataField="COUNT">
                                                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" />
                                                                                        </telerik:GridBoundColumn>
                                                                                    </Columns>
                                                                                </MasterTableView>
                                                                            </telerik:RadGrid>
                                                                        </div>
                                                                    </td>

                                                                    <td align="center" width="100%" style="padding-top: 30px;">
                                                                        <div id="ChartRenderAt">
                                                                        </div>
                                                                    </td>
                                                                </tr>

                                                                <tr id="tdKPIReport" style="display: none">
                                                                    <td></td>
                                                                    <td style="width: 80vw; padding-top: 40px;">
                                                                        <telerik:RadGrid ID="GridKPIReport" runat="server" AllowPaging="true" AutoGenerateColumns="false"
                                                                            Style="background-color: White; margin-top: -30px;" Skin="Metro">
                                                                            <HeaderStyle HorizontalAlign="Center" />
                                                                            <PagerStyle AlwaysVisible="true" Position="Top"></PagerStyle>
                                                                            <ItemStyle CssClass="ReportFont" HorizontalAlign="Center" />
                                                                            <AlternatingItemStyle CssClass="ReportFont" HorizontalAlign="Center" />
                                                                            <ClientSettings>
                                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true"></Scrolling>
                                                                                <ClientEvents OnRowDataBound="GridKPIReport_RowDataBound" />
                                                                            </ClientSettings>
                                                                            <MasterTableView ClientDataKeyNames="[KPI NAME],TARGET,[CURRENT VALUE],STATUS,REMARKS"
                                                                                NoMasterRecordsText="NO REQUEST FOUND." TableLayout="Fixed" PageSize="15">
                                                                                <Columns>
                                                                                    <telerik:GridBoundColumn HeaderText="KPI NAME" DataField="KPI NAME" UniqueName="[KPI_NAME]">
                                                                                        <HeaderStyle />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="TARGET" DataField="TARGET" UniqueName="TARGET">
                                                                                        <HeaderStyle />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="CURRENT VALUE" DataField="CURRENT VALUE" UniqueName="CURRENTVALUE">
                                                                                        <HeaderStyle />
                                                                                    </telerik:GridBoundColumn>

                                                                                    <telerik:GridBoundColumn HeaderText="STATUS" DataField="STATUS" UniqueName="STATUS">
                                                                                        <HeaderStyle />
                                                                                    </telerik:GridBoundColumn>

                                                                                    <telerik:GridBoundColumn HeaderText="REMARKS" DataField="REMARKS" UniqueName="REMARKS">
                                                                                        <HeaderStyle />
                                                                                    </telerik:GridBoundColumn>

                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                    </td>
                                                                </tr>
                                                                <tr id="tdDatewise" style="display: none">
                                                                    <td colspan="2">
                                                                        <div class="row" style="height: 1px">
                                                                            <div class="col-md-3" align="right">
                                                                            </div>
                                                                            <div class="col-md-2">
                                                                                <span style="position: absolute; margin-top: -6px; margin-left: 500px;">Total Count : <span id="spanRequestCount" style="font-weight: bold">0</span></span>
                                                                            </div>
                                                                        </div>
                                                                        <telerik:RadGrid ID="GridReport" runat="server" AllowPaging="true" AutoGenerateColumns="false"
                                                                            Style="min-height: 800px; background-color: White; margin-top: -30px;" Skin="Metro">
                                                                            <HeaderStyle HorizontalAlign="Center" />
                                                                            <PagerStyle AlwaysVisible="true" Position="Top"></PagerStyle>
                                                                            <ItemStyle CssClass="ReportFont" HorizontalAlign="Center" />
                                                                            <AlternatingItemStyle CssClass="ReportFont" HorizontalAlign="Center" />
                                                                            <ClientSettings>
                                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="780px"></Scrolling>
                                                                                <ClientEvents OnRowDataBound="GridDateWise_RowDataBound" OnCommand="GridDateWise_Command" />
                                                                            </ClientSettings>
                                                                            <MasterTableView ClientDataKeyNames="ROW_NO,REQUESTNO,REQUESTID,REQUESTSTATUSID,REQUESTLOCATIONID,DESTINATIONLOCATIONID,CATEGORYID,USERID,PORTERID,SUBPORTERID,CATEGORYNAME,FROM,TO,REQUESTDATE,REQUESTTIME,ASSIGNEDTIME,
                                                                                                                STARTTIME,ENDTIME,TAT,TTAT,MULTITASKFLAG,PRIORITY,PORTERREMARKS,REQUESTSTATUS,REQUESTORNAME,PORTERNAME,ISMULTIPORTER,REMARKS,ISADHOC,PATIENTID,REQUESTDESKREMARKS,PATIENTNAME,CANCELLEDAT,
                                                                                                                COMPLETEDREMARKS,ISRETURNREQUIRED,RETURNREQUESTOF,TATEXCEEDED,VIC, CONTACTNO,MULTITASKINDEX, QUANTITY,USER,LOGS,GENDER"
                                                                                NoMasterRecordsText="NO REQUEST FOUND." TableLayout="Fixed" PageSize="15">
                                                                                <Columns>
                                                                                    <telerik:GridBoundColumn HeaderText="DATE" DataField="REQUESTDATE" UniqueName="REQUESTDATE">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="REQ #" DataField="REQUESTNO" UniqueName="REQUESTNO">
                                                                                        <HeaderStyle Width="60px" />
                                                                                    </telerik:GridBoundColumn>

                                                                                    <telerik:GridTemplateColumn UniqueName="COMPLETEREMARKS" HeaderText="NOTES">
                                                                                        <HeaderStyle Width="130px" />
                                                                                        <ClientItemTemplate>
                                                                  
                                                                                        </ClientItemTemplate>
                                                                                    </telerik:GridTemplateColumn>
                                                                                    <telerik:GridTemplateColumn UniqueName="LOGS" HeaderText="LOGS">
                                                                                        <HeaderStyle Width="130px" />
                                                                                        <ClientItemTemplate>
                                                                  
                                                                                        </ClientItemTemplate>
                                                                                    </telerik:GridTemplateColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="REQ <br/> TIME" DataField="REQUESTTIME" UniqueName="REQUESTTIME">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>

                                                                                    <telerik:GridBoundColumn HeaderText="PORTER(S)" DataField="PORTERNAME" UniqueName="PORTERNAME">
                                                                                        <HeaderStyle Width="120px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="ASSIGNED <br/> TIME" DataField="ASSIGNEDTIME" UniqueName="ASSIGNEDTIME">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="ASSIGNED <br/> LOCATION" DataField="ASSIGNEDLOCATION" UniqueName="ASSIGNEDLOCATION" Display="false">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>

                                                                                    <telerik:GridBoundColumn HeaderText="ASSIGN. LOC <br/> TIMESTAMP" DataField="ASSIGNEDLOCATIONTIMESTAMP" UniqueName="ASSIGNEDLOCATIONTIMESTAMP" Display="false">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>

                                                                                    <telerik:GridBoundColumn HeaderText="START <br/> TIME" DataField="STARTTIME" UniqueName="STARTTIME">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>

                                                                                    <telerik:GridBoundColumn HeaderText="STARTED <br/> AT" DataField="STARTLOCATION" UniqueName="STARTLOCATION" Display="false">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>

                                                                                    <telerik:GridBoundColumn HeaderText="STARTED. LOC <br/> TIMESTAMP" DataField="STARTLOCATIONTIMESTAMP" UniqueName="STARTLOCATIONTIMESTAMP" Display="false">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>


                                                                                    <telerik:GridBoundColumn HeaderText="END <br/> TIME" DataField="ENDTIME" UniqueName="ENDTIME">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>

                                                                                    <telerik:GridBoundColumn HeaderText="COMPLETED <br/> AT" DataField="ENDLOCATION" UniqueName="ENDLOCATION" Display="false">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>

                                                                                    <telerik:GridBoundColumn HeaderText="COMPLETED. LOC <br/> TIMESTAMP" DataField="ENDLOCATIONTIMESTAMP" UniqueName="ENDLOCATIONTIMESTAMP" Display="false">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>



                                                                                    <telerik:GridBoundColumn HeaderText="RESPONSE TIME<br/>(Request to Start)" DataField="RSTIME" UniqueName="RSTIME">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="TAT(Start to End)<br/>  (MIN)" DataField="TAT" UniqueName="TAT">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="TAT(Request to End)<br/>  (MIN)" DataField="TTAT" UniqueName="TTAT">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="SITE" DataField="HOSPITAL" UniqueName="HOSPITAL" Display="false">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="FROM" DataField="FROM" UniqueName="FROM">
                                                                                        <HeaderStyle Width="200px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="TO" DataField="TO" UniqueName="TO">
                                                                                        <HeaderStyle Width="200px" />
                                                                                    </telerik:GridBoundColumn>

                                                                                    <telerik:GridBoundColumn HeaderText="TASK TYPE" DataField="CATEGORYNAME" UniqueName="CATEGORYNAME">
                                                                                        <HeaderStyle Width="120px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="KPI REFERENCE" DataField="KPI_Reference" UniqueName="KPI_Reference" Display="false">
                                                                                        <HeaderStyle Width="120px" />
                                                                                    </telerik:GridBoundColumn>

                                                                                    <telerik:GridBoundColumn HeaderText="QUANTITY" DataField="QUANTITY" UniqueName="QUANTITY" Display="false">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="REQUESTED BY" DataField="REQUESTORNAME" UniqueName="REQUESTORNAME">
                                                                                        <HeaderStyle Width="130px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="REMARKS" DataField="REQUESTDESKREMARKS" UniqueName="REMARKS" Display="false">
                                                                                        <HeaderStyle Width="160px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="PORTER <BR/> REMARKS" DataField="PORTERREMARKS" UniqueName="PORTERREMARKS">
                                                                                        <HeaderStyle Width="160px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText=" KPI met" DataField="TATEXCEEDED" UniqueName="KPIMET" Display="false">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="PATIENT<br/> NAME" DataField="PATIENTNAME" UniqueName="PATIENTNAME" Display="false">
                                                                                        <HeaderStyle Width="130px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="CONTACT<br/>  NO." DataField="CONTACTNO" UniqueName="CONTACTNO" Display="false">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>

                                                                                    <telerik:GridBoundColumn HeaderText="CANCEL <BR\> REASON" DataField="REMARKS" UniqueName="CANCELREMARKS">
                                                                                        <HeaderStyle Width="200px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="CANCELLED<br/>  TIME" DataField="CANCELLEDAT" UniqueName="CANCELLEDAT">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>

                                                                                    <telerik:GridBoundColumn HeaderText="CANCELLED<br/>  BY" DataField="UPDATEDBY" UniqueName="UPDATEDBY">
                                                                                        <HeaderStyle Width="100px" />
                                                                                    </telerik:GridBoundColumn>

                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                    </td>
                                                                </tr>

                                                                <tr id="tdPorterAudit" style="display: none">
                                                                    <td colspan="2">
                                                                        <!-- Total Count -->
                                                                        <div class="row" style="margin-bottom: 10px; margin-top: 20px; display: flex; align-items: center;">
                                                                            <div class="col-md-6" style="text-align: left; padding-left: 15px;">
                                                                                <span style="font-size: 16px; font-family: monospace; font-weight: bold; color: #333;">Total Count : <span id="spanPorterAuditCount" style="font-weight: bold; color: #0d6efd;">0</span>
                                                                                </span>
                                                                            </div>
                                                                        </div>

                                                                        <!-- THE GRID -->
                                                                        <telerik:RadGrid ID="GridPorterAudit" runat="server" CssClass="AuditGrid"
                                                                            AllowPaging="true" AutoGenerateColumns="false" Width="100%"
                                                                            Style="background-color: White; margin-top: 0; height: 500px;" Skin="Metro">
                                                                            <HeaderStyle HorizontalAlign="Left" />
                                                                            <PagerStyle AlwaysVisible="true" Position="Top"></PagerStyle>
                                                                            <ItemStyle CssClass="ReportFont" HorizontalAlign="Left" />
                                                                            <AlternatingItemStyle CssClass="ReportFont" HorizontalAlign="Left" />
                                                                            <ClientSettings>
                                                                                <ClientEvents OnCommand="GridPorterAudit_Command" />
                                                                            </ClientSettings>
                                                                            <MasterTableView ClientDataKeyNames="PorterName,Gender,RequestCount,LoginTime,LogoutTime"
                                                                                NoMasterRecordsText="NO AUDIT RECORDS FOUND." TableLayout="Fixed" PageSize="15" Width="100%">
                                                                                <Columns>
                                                                                    <telerik:GridBoundColumn HeaderText="PORTER NAME" DataField="PorterName" UniqueName="PorterName">
                                                                                        <HeaderStyle Width="30%" HorizontalAlign="Left" />
                                                                                        <ItemStyle HorizontalAlign="Left" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="GENDER" DataField="Gender" UniqueName="Gender">
                                                                                        <HeaderStyle Width="15%" HorizontalAlign="Left" />
                                                                                        <ItemStyle HorizontalAlign="Left" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="REQUEST COUNT" DataField="RequestCount" UniqueName="RequestCount">
                                                                                        <HeaderStyle Width="15%" HorizontalAlign="Center" />
                                                                                        <ItemStyle HorizontalAlign="Center" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="LOGIN TIME" DataField="LoginTime" UniqueName="LoginTime">
                                                                                        <HeaderStyle Width="20%" HorizontalAlign="Left" />
                                                                                        <ItemStyle HorizontalAlign="Left" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="LOGOUT TIME" DataField="LogoutTime" UniqueName="LogoutTime">
                                                                                        <HeaderStyle Width="20%" HorizontalAlign="Left" />
                                                                                        <ItemStyle HorizontalAlign="Left" />
                                                                                    </telerik:GridBoundColumn>
                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </div>
                                                    </td>
                                                </tr>
                                            </table>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <!-- /Right Panel -->

                    <div class="loaderElement" style="display: none">
                        <div class="loader-spinner"></div>
                    </div>

                </div>
            </div>
        </div>


        <div class="modal fade" id="ModalChangepwd" tabindex="-1" aria-labelledby="reportsModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered modal-fullscreen-md-down">
                <div class="modal-content">

                    <div class="modal-header">
                        <h6 class="modal-title"><span id="canReqIDpwd"></span>
                            &nbsp;&nbsp;CHANGE PASSWORD</h6>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" style="width: 20px; height: 20px;">
                            <img src="../images/close-white.svg">
                        </button>
                    </div>
                    <div class="headFoot" style="height: 0px; margin-top: -2px;">
                    </div>
                    <div id="Div2pwd" align="center" style="overflow-y: auto;">
                        <div id="CancelReasonContentpwd" class="Content" style="min-height: 320px">
                            <div id="DivCPContent" class="ContentCP" align="center" style="margin-top: 25px;">

                                <table class="Custfont" style="min-width: 350px; min-height: 160px; font-size: 14px; font-weight: 500;"
                                    cellpadding="5" cellspacing="5">
                                    <tr>
                                        <td>Current Password
                                        </td>
                                        <td align="center">
                                            <asp:TextBox ID="TxtCurPassword" runat="server" Width="180px" class="txtpwd" ClientIDMode="Static"
                                                Style="border: 1px solid #ded6d6 !important; margin-bottom: 0px !important; padding-left: 5px"
                                                TextMode="Password"></asp:TextBox>
                                            <asp:Label ID="ErCurrent" runat="server" Text="*" ForeColor="Red" Font-Size="Medium"
                                                ClientIDMode="Static" CssClass="Custfont" Style="visibility: hidden"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>New Password
                                        </td>
                                        <td align="center">
                                            <asp:TextBox ID="TxtPassword" runat="server" Width="180px" class="txtpwd" ClientIDMode="Static"
                                                Style="border: 1px solid #ded6d6 !important; margin-bottom: 0px !important; padding-left: 5px"
                                                TextMode="Password"></asp:TextBox>
                                            <asp:Label ID="ErPassword" runat="server" Text="*" ForeColor="Red" Font-Size="Medium"
                                                ClientIDMode="Static" CssClass="Custfont" Style="visibility: hidden"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>Confirm Password
                                        </td>
                                        <td align="center">
                                            <asp:TextBox ID="TxtConfirmPassword" runat="server" Width="180px" class="txtpwd" ClientIDMode="Static"
                                                Style="border: 1px solid #ded6d6 !important; margin-bottom: 0px !important; padding-left: 5px"
                                                TextMode="Password"></asp:TextBox>
                                            <asp:Label ID="ErCPassword" runat="server" Text="*" ForeColor="Red" Font-Size="Medium"
                                                ClientIDMode="Static" CssClass="Custfont" Style="visibility: hidden"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="2">
                                            <table width="90%" align="center">
                                                <tr>
                                                    <td valign="middle" align="center"></td>
                                                    <td align="right">
                                                        <div class="section-head-right d-flex align-items-center">
                                                            <!-- <div class="date">
                                        <img src="../images/spiral-calendar.png" alt="Date"> 03-Mar-2023
                                    </div> -->

                                                        </div>
                                                        <div class="export-link" onclick="ValidatePassword()">
                                                            <a href="#" class="btn btn-secondary">
                                                                <img src="../images/memo.png" alt="Change">
                                                                Change
                                                            </a>
                                                        </div>
                                                        <%--<asp:Button ID="BtnSave" runat="server" Text="CHANGE" Style="background-color: rgba(32, 72, 132, 1);
                                                    border: none; padding: 5px 10px; color: white; font-weight: lighter !important;
                                                    font-size: 14px; border-radius: 0px !important; font-family: monospace;" OnClientClick="ValidatePassword();return false;" />--%>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>

                            </div>
                            <div style="text-align: justify;">
                                <span style="color: red; /* font-size: 15px; */">*</span><%-- The password must contain at least one digit and one lowercase English character and one uppercase English character and one special character from the specified set [!@#$%^&amp;*()\-+.]--%>

                                <div id="message">
                                    <h6>Password must contain the following:</h6>
                                    <p id="letter" class="invalid">A lowercase letter</p>
                                    <p id="capital" class="invalid">A capital (uppercase) letter</p>
                                    <p id="splChar" class="invalid">A special harecter [!@#$%^&*()\-+.] letter</p>

                                    <p id="number" class="invalid">A number</p>
                                    <p id="length" class="invalid">Minimum 12 characters</p>
                                </div>
                            </div>
                        </div>

                    </div>
                </div>
            </div>
        </div>

        <div class="modal fade" id="ModalReqLogs" tabindex="-1" aria-labelledby="reportsModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered modal-md" style="min-width: 800px;">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">
                            <img src="../images/Logr.png" alt="Logs" style="width: 35px;" />&nbsp;
                            <span id="spanLogReq" style="font-size: 18px;"></span>
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" style="width: 20px; height: 20px;">
                            <img src="../images/close-white.svg">
                        </button>
                    </div>
                    <div class="modal-body" style="height: 650px;">
                        <form>
                            <div class="row">

                                <div class="col-md-12">
                                    <div id="divReqLogs" class="completeRemarks" style="display: none; max-height: 600px; overflow-y: auto; padding: 5px;">
                                    </div>
                                </div>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
        <div class="modal fade addTask" id="addTask" data-backdrop="static" tabindex="-1" aria-labelledby="addTaskLabel" aria-hidden="true">
            <div class="modal-dialog modal-xxl">
                <div class="modal-content">
                    <div class="search-header" style="display: none;">
                        <div class="search-wrap shadow">
                            <div class="search-box">
                                <form>
                                    <input type="search" maxlength="30" autocomplete="off" class="form-control">
                                    <input type="submit" value="Search" class="search-submit">
                                </form>
                            </div>
                        </div>
                    </div>
                    <div class="modal-body">
                        <div class="d-flex justify-content-between">
                            <div class="form-wrap me-4">
                                <div class=" align-items-center justify-content-between mb-4">
                                    <%--d-flex--%>


                                    <div style="font-family: monospace;" class="row">
                                        <div class="col-md-4">
                                            <h5><span id="TaskHeader"></span></h5>
                                        </div>
                                        <div class="col-md-6" style="text-align: right;">
                                            <h5><span id="ReqUserLogin" style="margin-left: 20px; font-size: 19px;"></span></h5>
                                        </div>
                                        <div class="col-md-2" style="text-align: center;">
                                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close">
                                                <img src="../images/close-white.svg">
                                            </button>
                                        </div>
                                    </div>
                                    <%--<h5 style="font-family: monospace; width: 700px;"><span id="TaskHeader"></span><span id="ReqUserLogin" style="margin-left: 200px; font-size: 19px;"></span></h5>
                                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close">
                                        <img src="../images/close-white.svg">
                                    </button>--%>
                                </div>
                                <form id="formRequest">
                                    <div class="row">
                                        <div class="col-md-12" id="divReqDate">
                                            <div class="mb-3">
                                                <h5 style="font-family: monospace; width: 700px; font-size: 20px;"><span id="spanRequestDate"></span></h5>
                                            </div>
                                        </div>

                                        <div class="col-md-6" id="containerFrom">
                                            <div class="mb-3">
                                                <label>From</label>
                                                <textarea maxlength="50" name="txtFromLoc" rows="1" class="form-control" placeholder="-- Select --" id="txtFromLoc" style="padding: 15px;"></textarea>
                                            </div>
                                        </div>

                                        <div class="col-md-6" id="containerTo">
                                            <div class="mb-3">
                                                <label>To</label>
                                                <textarea maxlength="50" name="txtToLoc" rows="1" class="form-control" placeholder="-- Select --" id="txtToLoc" style="padding: 15px;"></textarea>
                                            </div>
                                        </div>

                                        <div class="col-md-12" id="containerCat" style="background-color: #6dadff; padding: 5px;">
                                            <div class="row align-items-center" style="padding: 10px;">
                                                <div class="col-md-1"></div>
                                                <div class="col-md-2">
                                                    <label>Task Type</label>
                                                </div>
                                            </div>
                                            <div class="icon-section" id="ReqCategories">
                                            </div>
                                        </div>

                                        <div class="col-md-12" id="containerKPI" style="height: 10px; background-color: #76aeff; display: none;">
                                            <table style="height: 74px; position: absolute; background: white; width: 470px;" cellpadding="8px">

                                                <tr style="border: 3px solid white;">
                                                    <td style="text-align: center; width: 130px; background-color: #7eafff;">
                                                        <label style="font-size: 15px;">
                                                            KPI
                                                            <br />
                                                            Response</label></td>
                                                    <td style="text-align: center; width: 105px;">
                                                        <label id="lblKPITS" style="font-size: 14px;">- </label>
                                                    </td>
                                                    <td style="text-align: center; width: 130px; background-color: #7eafff;">
                                                        <label style="font-size: 15px;">
                                                            KPI
                                                            <br />
                                                            Completion</label></td>

                                                    <td style="text-align: center; width: 105px;">
                                                        <label id="lblKPITE" style="font-size: 14px;">- </label>
                                                    </td>
                                                </tr>

                                            </table>
                                        </div>
                                        <div class="col-md-12" id="containerMP" style="padding-top: 0px; margin-bottom: 30px; background-color: #76aeff;">
                                            <table style="width: 100%;">
                                                <tr>
                                                    <td>
                                                        <div align="right">
                                                            <table style="background-color: white; margin-bottom: -1px; border-radius: 5px 5px 0px 0px;">
                                                                <tr>
                                                                    <td style="padding-left: 10px; padding-top: 10px;">
                                                                        <label>Two Porters</label></td>
                                                                    <td style="padding-left: 20px; padding-right: 10px;">
                                                                        <label class="switch">
                                                                            <input type="checkbox" id="chkMultiPorter">
                                                                            <span class="slider round"></span>
                                                                        </label>
                                                                    </td>
                                                                </tr>
                                                            </table>


                                                            <%-- <img src="../images/NoMCheck.jpg" id="chkMultiPorter" class="MultiPorter">--%>
                                                        </div>
                                                    </td>
                                                </tr>
                                            </table>

                                        </div>

                                        <div class="col-md-7" id="containerPatient" style="display: none">
                                            <div class="row mb-3">
                                                <label>Patient Details <span style="font-size: 11px">(Name/ DOB / Hospital No)</span></label>
                                                <div class="col-md-12">
                                                    <textarea maxlength="50" name="txtPatientName" rows="3" class="form-control" placeholder="Name" id="txtPatientName"></textarea>

                                                    <div class="row">
                                                        <div class="col-md-6">
                                                        </div>

                                                        <div class="col-md-3" style="display: none;">
                                                            <label>DOB </label>
                                                            <input type="date" id="txtPatientDOB" class="form-control" style="padding: 20px 12px;">
                                                        </div>
                                                        <div class="col-md-3" style="display: none;">
                                                            <label>Hospital No. </label>
                                                            <textarea maxlength="50" name="txtPatientHNO" rows="2" class="form-control" placeholder="Hospital No." id="txtPatientHNO"></textarea>

                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <div class="col-md-4" style="display: none">
                                            <div class="mb-3" style="margin-top: 5px;">
                                                <label>Quantity <span style="font-size: 11px">(optional)</span></label>
                                                <textarea maxlength="50" name="txtQty" rows="3" class="form-control" placeholder="Quantity" id="txtQty"></textarea>
                                            </div>
                                        </div>


                                        <div class="col-md-4" style="box-shadow: none;" id="divGender">
                                            <fieldset>
                                                <legend style="margin-top: -25px; background: white; width: 200px; color: #808080 !important;">PORTER PREFERENCE
            <br>
                                                    <span style="font-size: 11px; float: right;">(optional)</span></legend>
                                                <div class="row">
                                                    <div class="col-md-6" style="cursor: pointer;">
                                                        <div class="row">
                                                            <div class="col-md-3">
                                                                <img src="../images/CNoCheck.png" style="width: 25px; margin-top: 20px;" id="chkMale">
                                                            </div>
                                                            <div class="col-md-6" style="cursor: pointer;">
                                                                <img src="../images/Male.png" style="width: 70px">
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <div class="col-md-6" style="cursor: pointer;">
                                                        <div class="row">
                                                            <div class="col-md-3">
                                                                <img src="../images/CNoCheck.png" style="width: 25px; margin-top: 20px;" id="chkFemale">
                                                            </div>
                                                            <div class="col-md-6">
                                                                <img src="../images/Female.png" style="width: 70px">
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>
                                            </fieldset>
                                        </div>
                                    </div>
                                    <div class="col" align="right">

                                        <div class="RequestIcons" style="padding: 10px; box-shadow: none;">
                                            <div class="mb-3 row">
                                                <div class="col-sm-6">
                                                    <button type="button" class="btn btn-outline w-100"
                                                        data-bs-dismiss="modal">
                                                        <img src="../images/multiply.svg">
                                                        Close</button>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </form>
                            </div>

                            <div class="custom-calendar-wrap" style="display: none">

                                <div class="RequestIcons" style="padding: 20px">


                                    <div class="col-md-12" id="containerRequestor" style="padding: 15px 10px;">
                                        <div class="mb-3">
                                            <label>Requestor Name</label>
                                            <textarea maxlength="50" name="txtRequestorName" rows="2" class="form-control" placeholder="Requestor Name" id="txtRequestorName"></textarea>
                                        </div>
                                    </div>

                                    <div class="col-md-12" id="containerContact">
                                        <div class="mb-3">
                                            <label>Contact No. <span style="font-size: 11px">(optional)</span></label>
                                            <textarea maxlength="50" name="txtContactNumber" rows="2" class="form-control" placeholder="Contact No." id="txtContactNumber"></textarea>
                                        </div>
                                    </div>

                                    <div class="col-md-12">
                                        <div class="mb-3">
                                            <label>Remarks</label>
                                            <div id="divSelRemarks">
                                                <select name="search_Remarks" id="search_Remarks" tabindex="10" multiple="multiple" class="form-control search_test" style="margin-bottom: 10px; background-color: white !important;"></select>
                                            </div>
                                            <textarea maxlength="100" name="task-description" rows="4" class="form-control" placeholder="Remarks" id="txtRemarks" style="display: inline-block;"></textarea>
                                        </div>
                                    </div>
                                    <div id="divEditRemarks" class="col-md-12">

                                        <div class="col-md-12" id="divPorterRemarks">
                                            <div class="mb-3">
                                                <label>Porter Remarks</label>
                                                <textarea maxlength="100" name="task-description" rows="4" class="form-control" placeholder="Porter Remarks" id="txtPorterRemarks" style="display: inline-block;"></textarea>
                                            </div>
                                        </div>
                                        <br />
                                        <div class="col-md-12" id="divCancelRemarks">
                                            <label>Cancel Remarks</label>
                                            <div id="divSelCRemarks">
                                                <select name="selectFloor" id="search_CancelRemarks" tabindex="12" multiple="multiple" class="form-control search_test" style="margin-bottom: 10px; background-color: white !important;"></select>
                                            </div>
                                            <textarea maxlength="100" name="task-description" rows="3" class="form-control" placeholder="Cancel Remarks" id="txtCanceRemarks" style="display: inline-block;"></textarea>
                                        </div>
                                    </div>
                                </div>

                                <div class="RequestIcons" style="padding: 10px">
                                    <div class="mb-3 row">
                                        <div class="col-sm-6">
                                            <button type="button" class="btn btn-outline w-100"
                                                data-bs-dismiss="modal">
                                                <img src="../images/multiply.svg">
                                                Close</button>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <div class="modal fade" id="modalReqAlert" tabindex="-1" aria-labelledby="reportsModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered modal-md">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title" id="NRSuccess">Success</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close">
                            <img src="../images/close-white.svg">
                        </button>
                    </div>
                    <div class="modal-body">
                        <form>
                            <div class="row">
                                <div class="col-md-12">
                                    <div class="mb-3 text-center">
                                        <img src="../images/icon-success.gif" alt="Icon Success">
                                    </div>
                                    <div class="mb-3 text-center">
                                        <span id="LBLRequestResult"></span>
                                    </div>
                                </div>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
        <div class="modal fade" id="modalAlert" tabindex="-1" aria-labelledby="reportsModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered modal-md">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">Alert</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close">
                            <img src="../images/close-white.svg">
                        </button>
                    </div>
                    <div class="modal-body">
                        <form>
                            <div class="row">
                                <div class="col-md-12">
                                    <div class="mb-3 text-center">
                                        <img src="../images/priority.png" alt="Icon Success">
                                    </div>
                                    <div class="mb-3 text-center">
                                        <span>Generating report. This may take few seconds, please wait..</span>
                                    </div>
                                </div>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
        <div class="modal fade" id="modalSuccess" tabindex="-1" aria-labelledby="reportsModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered modal-md">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">Success</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close">
                            <img src="../images/close-white.svg">
                        </button>
                    </div>
                    <div class="modal-body">
                        <form>
                            <div class="row">
                                <div class="col-md-12">
                                    <div class="mb-3 text-center">
                                        <img src="../images/icon-success.gif" alt="Icon Success">
                                    </div>
                                </div>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
        <div class="modal fade" id="ModalDoneAddRemarks" tabindex="-1" aria-labelledby="reportsModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered modal-md">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">Success</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close">
                            <img src="../images/close-white.svg">
                        </button>
                    </div>
                    <div class="modal-body">
                        <form>
                            <div class="row">
                                <div class="col-md-12">
                                    <div class="mb-3 text-center">
                                        <img src="../images/icon-success.gif" alt="Icon Success">
                                    </div>
                                    <div class="mb-3 text-center">
                                        <span style="font-size: 11pt;">Notes subimtted Successfully </span>
                                    </div>
                                </div>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>

        <!-- Success Modal -->
        <div class="modal fade" id="ModalCompleteNotes" tabindex="-1" aria-labelledby="reportsModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered modal-md">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">Notes
                            <img src="../images/memo.png" alt="Notes" />
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close">
                            <img src="../images/close-white.svg">
                        </button>
                    </div>
                    <div class="modal-body" style="height: 630px;">
                        <form>

                            <div class="row">

                                <div id="divCompleteselect" class="col-md-12">
                                    <select name="selectFloor" id="search_CompleteRemarks" tabindex="11" multiple="multiple" class="form-control search_test" onchange="OnChangeRemarks(this,'txtCompleteRemarks');return false;" style="margin-bottom: 10px; background-color: white !important;"></select>
                                </div>

                            </div>
                            <div class="row">
                                <div class="col-md-8">
                                    <textarea maxlength="100" name="txtComRemarks" rows="3" class="form-control" placeholder=" Notes " id="txtComRemarks" style="display: inline-block;"></textarea>
                                </div>
                                <div class="col-md-4">
                                    <div class="row">

                                        <div class="col-md-3" align="center" style="padding-top: 17px;">
                                            <img src="../images/NoMCheck.jpg" id="chkMitigationCom" style="width: 20px; cursor: pointer;" onclick="setCheck(this);">
                                        </div>
                                        <div class="col-md-9 mb-3" align="center" style="margin-top: 10px; margin-bottom: 3px !important;">
                                            <label style="font-weight: 600; color: white; margin-bottom: 6px; background-color: #0a57c7; padding: 5px; margin-left: -10px; text-decoration: underline;"
                                                onclick="setCheckbyID('chkMitigationCom');">
                                                Mitigation
                                            </label>
                                        </div>
                                        <div class="col-md-8" align="right">
                                            <div class="col-sm-6">
                                                <button type="button" class="btn btn-secondary " onclick="submitNotes();" style="padding: 7px 13px;">
                                                    <img
                                                        src="../images/envelope.png">
                                                    Submit</button>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-12">
                                    <div id="divComNotes" class="completeRemarks" style="display: none; max-height: 400px; overflow-y: auto; padding: 5px;">
                                    </div>
                                </div>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>

        <div id="ModalLoading" class="modal fade" role="dialog" style="display: none; padding-right: 17px; background-color: whiteb3;">
            <div class="modal-dialog modal-dialog-centered modal-md">
                <div class="modal-dialogLoc" align="center">
                    <table style="margin-top: 100px;">
                        <tr>
                            <td>
                                <img id="LoadingGif" style="width: 80px; border-radius: 5px;"
                                    src="../Images/LoadingN.gif" />
                            </td>
                        </tr>
                    </table>
                </div>
            </div>
        </div>

        <!-- JS CSS -->
        <script src="../js/bootstrap.bundle.min.js"></script>
        <script src="../js/jquery.sumoselect.min.js"></script>
        <script src="../js_v1/style_v1.js"></script>
    </form>
</body>
</html>
