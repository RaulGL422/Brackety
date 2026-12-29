package dev.rgal.brackety.event;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.handler.MappedInterceptor;

@Configuration
class EventBlockConfig {

    // Not for the superadmin, who fixes the event while it is blocked.
    @Bean
    MappedInterceptor eventBlockInterceptor(EventBlock block) {
        return new MappedInterceptor(new String[] {"/api/**"}, new String[] {"/api/v1/admin/**"}, block);
    }
}
