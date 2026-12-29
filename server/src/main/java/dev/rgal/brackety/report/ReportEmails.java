package dev.rgal.brackety.report;

import dev.rgal.brackety.notifications.Email;
import dev.rgal.brackety.notifications.EmailService;
import java.util.Locale;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.MessageSource;
import org.springframework.stereotype.Component;
import org.springframework.web.util.HtmlUtils;

/**
 * Tells the superadmin that there is a new report. Only its type: what the author wrote may name a minor, so it
 * stays in the database (Raul, 2026-12-29).
 */
@Component
class ReportEmails {

    private static final Locale LOCALE = Locale.forLanguageTag("es");

    private final EmailService emails;
    private final MessageSource messages;
    private final String superadmin;
    private final String adminUrl;

    ReportEmails(
            EmailService emails,
            MessageSource messages,
            @Value("${brackety.superadmin.email}") String superadmin,
            @Value("${brackety.admin-base-url}") String adminUrl) {
        this.emails = emails;
        this.messages = messages;
        this.superadmin = superadmin;
        this.adminUrl = adminUrl;
    }

    void created(ReportType type) {
        if (superadmin.isBlank()) {
            return;
        }
        var typeName = text("report-type." + type.name());
        var subject = text("email.report.subject", typeName);
        var body = text("email.report.body", typeName);
        var plain = body;
        var html = "<p>" + HtmlUtils.htmlEscape(body) + "</p>";
        if (!adminUrl.isBlank()) {
            var action = text("email.report.action");
            plain += "\n\n" + action + ": " + adminUrl;
            html += "<p><a href=\"%s\">%s</a></p>"
                    .formatted(HtmlUtils.htmlEscape(adminUrl), HtmlUtils.htmlEscape(action));
        }
        emails.send(new Email(superadmin, subject, plain, html, adminUrl));
    }

    private String text(String key, Object... args) {
        return messages.getMessage(key, args, LOCALE);
    }
}
