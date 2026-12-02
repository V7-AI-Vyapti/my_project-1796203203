import { Module } from '@nestjs/common';
import { GeneratedAccessPolicyModule } from '../../access-policy/access-policy.module';

@Module({
    imports: [GeneratedAccessPolicyModule],
    controllers: [],
    providers: [],
})
export class GeneratedCrudApiModule {}
