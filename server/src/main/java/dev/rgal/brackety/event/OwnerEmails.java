package dev.rgal.brackety.event;

import dev.rgal.brackety.auth.account.AccountRepository;
import dev.rgal.brackety.notifications.Email;
import dev.rgal.brackety.notifications.EmailService;
import java.util.Locale;
import java.util.function.Function;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.MessageSource;
import org.springframework.stereotype.Component;
import org.springframework.web.util.HtmlUtils;

/** Emails to an event's owner, in their language, with the button to its club panel. */
@Component
public class OwnerEmails {

    private final AccountRepository accounts;
    private final EmailService emails;
    private final MessageSource messages;
    private final String baseUrl;

    OwnerEmails(
            AccountRepository accounts,
            EmailService emails,
            MessageSource messages,
            @Value("${brackety.public-base-url}") String baseUrl) {
        this.accounts = accounts;
        this.emails = emails;
        this.messages = messages;
        this.baseUrl = baseUrl.endsWith("/") ? baseUrl.substring(0, baseUrl.length() - 1) : baseUrl;
    }

    /** {@code key}: its texts are {@code key.subject} and {@code key.body}; {0} is the event's name, then {@code more}. */
    public void send(Event event, String key, Object... more) {
        send(event, key, baseUrl + "/events/" + event.getId() + "/club", locale -> more);
    }

    /** For an event its club no longer opens; {@code detail}: {1}, in their language. */
    public void sendWithoutLink(Event event, String key, Function<Locale, String> detail) {
        send(event, key, null, locale -> new Object[] {detail.apply(locale)});
    }

    private void send(Event event, String key, String link, Function<Locale, Object[]> details) {
        accounts.findById(event.getOwnerAccountId()).ifPresent(owner -> {
            var locale = Locale.forLanguageTag(owner.getLocale());
            var more = details.apply(locale);
            var args = new Object[more.length + 1];
            args[0] = event.getName();
            System.arraycopy(more, 0, args, 1, more.length);
            var subject = messages.getMessage(key + ".subject", args, locale);
            var body = messages.getMessage(key + ".body", args, locale);
            var footer = messages.getMessage("email.footer", null, locale);
            var action = messages.getMessage("email.phase.action", null, locale);
            var plain = body + "\n\n" + (link == null ? "" : action + ": " + link + "\n\n") + footer;
            var button = link == null
                    ? ""
                    : "<p><a href=\"%s\">%s</a></p>"
                            .formatted(HtmlUtils.htmlEscape(link), HtmlUtils.htmlEscape(action));
            var html = "<p>%s</p>%s<p><small>%s</small></p>"
                    .formatted(HtmlUtils.htmlEscape(body), button, HtmlUtils.htmlEscape(footer));
            emails.send(new Email(owner.getEmail(), subject, plain, html, link));
        });
    }
}
