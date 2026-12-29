package dev.rgal.brackety.event;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.handler.MappedInterceptor;

@Configuration
class EventBlockConfig {

    // Not for the superadmin, who fixes the event while it is blocked. The interceptor is made here and not a
    // component: @WebMvcTest slices load every one, and they have no database.
    @Bean
    MappedInterceptor eventBlockInterceptor(EventBlock block) {
        var interceptor = new HandlerInterceptor() {
            @Override
            public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
                block.check(request, handler);
                return true;
            }
        };
        return new MappedInterceptor(new String[] {"/api/**"}, new String[] {"/api/v1/admin/**"}, interceptor);
    }
}
