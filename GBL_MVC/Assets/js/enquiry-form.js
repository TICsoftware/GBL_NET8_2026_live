$(document).ready(function () {

    bindEnquiryInputFilters();

    $(document).on("submit", "#enquiryForm", function (e) {
        e.preventDefault();

        sanitizeEnquiryFields();

        if (!validateEnquiryForm())
            return;

        var $form = $(this);
        var formData = $form.serializeArray();

        // Ensure checkboxes post correctly
        formData = formData.filter(function (item) {
            return item.name !== "AcceptTerms" && item.name !== "NotRobot";
        });
        formData.push({ name: "AcceptTerms", value: $("#AcceptTerms").prop("checked") ? "true" : "false" });
        formData.push({ name: "NotRobot", value: $("#NotRobot").prop("checked") ? "true" : "false" });

        var token = $form.find('input[name="__RequestVerificationToken"]').val();

        $.ajax({
            url: "/enquiry/submit",
            type: "POST",
            data: $.param(formData),
            headers: token ? { "RequestVerificationToken": token } : {},
            beforeSend: function () {
                $("#enquiryMessage").empty();
                $("#enquirySubmitBtn")
                    .prop("disabled", true)
                    .find(".site-btn__label")
                    .text("Submitting...");
            },
            success: function (response) {
                restoreSubmitButton();

                if (response && response.status) {
                    var productName = $("#ProductName").val();
                    var productPage = $("#ProductPageName").val();
                    $form[0].reset();
                    $("#ProductName").val(productName);
                    $("#ProductPageName").val(productPage);
                    $("#Country").val("India");
                    $("#CountryCode").val("+91");
                    $(".enquiry-country__value").text("India");
                    $(".enquiry-country__btn, .enquiry-phone__code-btn").removeClass("is-selected");
                    $(".enquiry-phone__code-value").text("+91");
                    $(".enquiry-phone__flag").html('<img src="/Assets/images/flags/in.svg" alt="" width="22" height="16">');
                    $('[data-valmsg-for]').text("");

                    $("#enquiryMessage").html(
                        '<div class="cu-form-alert cu-form-alert--success">' + response.message + "</div>"
                    );

                    var $modalScroll = $("#enquiryMessage").closest(".enquiry-modal__scroll");
                    if ($modalScroll.length) {
                        $modalScroll.animate({
                            scrollTop: Math.max(0, $("#enquiryMessage").position().top - 24)
                        }, 400);
                    } else {
                        $("html, body").animate({
                            scrollTop: $("#enquiryMessage").offset().top - 100
                        }, 500);
                    }
                } else {
                    if (response && response.errors) {
                        $.each(response.errors, function (key, msg) {
                            $('[data-valmsg-for="' + key + '"]').text(msg || "");
                        });
                    }
                    $("#enquiryMessage").html(
                        '<div class="cu-form-alert cu-form-alert--error">' + ((response && response.message) || "Something went wrong.") + "</div>"
                    );
                }
            },
            error: function (xhr) {
                restoreSubmitButton();
                var msg = "Something went wrong. Please try again.";
                if (xhr && xhr.status === 400) {
                    msg = "Security token expired. Please refresh the page and try again.";
                } else if (xhr && xhr.responseJSON && xhr.responseJSON.message) {
                    msg = xhr.responseJSON.message;
                }
                $("#enquiryMessage").html(
                    '<div class="cu-form-alert cu-form-alert--error">' + msg + "</div>"
                );
            }
        });
    });

    function restoreSubmitButton() {
        $("#enquirySubmitBtn")
            .prop("disabled", false)
            .find(".site-btn__label")
            .text("Submit");
    }

    var isValid = true;
    var emailPattern = /^[a-zA-Z0-9][a-zA-Z0-9._%+-]*[a-zA-Z0-9]@[a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9](?:\.[a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9])*\.[a-zA-Z]{2,}$/;

    function setError(name, message) {
        $('[data-valmsg-for="' + name + '"]').text(message || "");
        if (message) isValid = false;
    }

    function sanitizeByFilter(type, value) {
        value = value || "";
        if (type === "name") {
            return value.replace(/[^A-Za-z\s.]/g, "");
        }
        if (type === "digits") {
            return value.replace(/\D/g, "").slice(0, 20);
        }
        if (type === "email") {
            return value.replace(/[^A-Za-z0-9._%+\-@]/g, "");
        }
        return value.replace(/[`^~<>{}]/g, "");
    }

    function applyFieldFilter(el) {
        if (!el) return;
        var type = el.getAttribute("data-enquiry-filter");
        if (!type) return;
        var next = sanitizeByFilter(type, el.value);
        if (el.value !== next) el.value = next;
    }

    function sanitizeEnquiryFields() {
        $("#enquiryForm [data-enquiry-filter]").each(function () {
            applyFieldFilter(this);
        });
    }

    function bindEnquiryInputFilters() {
        $(document).on("input", "#enquiryForm [data-enquiry-filter]", function () {
            applyFieldFilter(this);
        });
        $(document).on("paste", "#enquiryForm [data-enquiry-filter]", function () {
            var el = this;
            window.setTimeout(function () {
                applyFieldFilter(el);
            }, 0);
        });
        sanitizeEnquiryFields();
    }

    function validateOptionalText(id) {
        var value = ($("#" + id).val() || "").trim();
        if (!value) return;
        if (/[`^~<>{}]/.test(value)) setError(id, "Please enter valid characters.");
    }

    function validatePhoneField(id, label, required) {
        var raw = ($("#" + id).val() || "").trim();

        if (!raw) {
            if (required) setError(id, "Please enter " + label + ".");
            return;
        }

        if (!/^[0-9]{10,20}$/.test(raw)) {
            setError(id, "Enter a valid " + label.toLowerCase() + " (10-20 digits).");
        }
    }

    function validateEnquiryForm() {
        $('[data-valmsg-for]').text("");
        isValid = true;

        var name = ($("#FullName").val() || "").trim();
        if (!name) setError("FullName", "Please enter your name.");
        else if (!/^[A-Za-z][A-Za-z\s.]*$/.test(name)) setError("FullName", "Only alphabets, spaces and '.' are allowed.");
        else if (name.length > 100) setError("FullName", "Name cannot exceed 100 characters.");

        var company = ($("#CompanyName").val() || "").trim();
        if (!company) setError("CompanyName", "Please enter company name.");
        else if (/[`^~<>{}]/.test(company)) setError("CompanyName", "Please enter valid characters.");

        validateOptionalText("StreetAddress");
        validateOptionalText("City");
        validateOptionalText("State");

        var country = ($("#Country").val() || "").trim();
        if (!country) setError("Country", "Please select country.");

        validatePhoneField("Phone", "Phone", false);
        validatePhoneField("Mobile", "Mobile", true);

        var code = ($("#CountryCode").val() || "").trim();
        if (!code || !/^\+?[0-9]{1,4}$/.test(code)) {
            setError("CountryCode", "Enter a valid country code.");
        }

        var email = ($("#Email").val() || "").trim();
        if (!email) setError("Email", "Please enter email.");
        else if (!emailPattern.test(email) || /[<>]/.test(email)) {
            setError("Email", "Enter a valid email address.");
        }

        validateOptionalText("BusinessType");
        validateOptionalText("EnquiryDetails");

        if (!$("#AcceptTerms").prop("checked")) {
            setError("AcceptTerms", "Please accept the privacy policy and terms of use.");
        }

        if (!$("#NotRobot").prop("checked")) {
            setError("NotRobot", "Please confirm you are not a robot.");
        }

        if (!$("#ProductName").val()) {
            setError("ProductName", "Product is required.");
        }

        return isValid;
    }
});
