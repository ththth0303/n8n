import { UserRepository, ProjectRepository, GLOBAL_MEMBER_ROLE, GLOBAL_ADMIN_ROLE } from '@n8n/db';
import { Command } from '@n8n/decorators';
import { Container } from '@n8n/di';
import { z } from 'zod';

import { PasswordUtility } from '@/services/password.utility';
import { BaseCommand } from '../base-command';

const flagsSchema = z.object({
	email: z.string().email().describe('Email address of the user to create'),
	firstName: z.string().describe('First name of the user').optional(),
	lastName: z.string().describe('Last name of the user').optional(),
	password: z.string().min(8).describe('Password for the user (minimum 8 characters)'),
	role: z
		.enum(['member', 'admin'])
		.describe('Role of the user (member or admin)')
		.default('member'),
});

@Command({
	name: 'user-management:create',
	description: 'Create a new local user',
	examples: [
		'--email=user@example.com --password=SecurePass123!',
		'--email=user@example.com --password=SecurePass123! --firstName=John --lastName=Doe',
		'--email=admin@example.com --password=SecurePass123! --role=admin',
	],
	flagsSchema,
})
export class CreateUser extends BaseCommand<z.infer<typeof flagsSchema>> {
	async run(): Promise<void> {
		const { flags } = this;

		if (!flags.email) {
			this.logger.info('An email with --email must be provided');
			return;
		}

		if (!flags.password) {
			this.logger.info('A password with --password must be provided (minimum 8 characters)');
			return;
		}

		const userRepository = Container.get(UserRepository);
		const projectRepository = Container.get(ProjectRepository);
		const passwordUtility = Container.get(PasswordUtility);

		// Check if user already exists
		const existingUser = await userRepository.findOneBy({ email: flags.email });
		if (existingUser) {
			this.logger.error(`User with email ${flags.email} already exists`);
			throw new Error(`User with email ${flags.email} already exists`);
		}

		// Determine role
		const roleSlug = flags.role === 'admin' ? GLOBAL_ADMIN_ROLE.slug : GLOBAL_MEMBER_ROLE.slug;

		// Hash password
		const hashedPassword = await passwordUtility.hash(flags.password);

		// Create user with project
		this.logger.info(`Creating user ${flags.email} with role ${roleSlug}...`);

		const { user, project } = await userRepository.createUserWithProject({
			email: flags.email,
			firstName: flags.firstName || undefined,
			lastName: flags.lastName || undefined,
			password: hashedPassword,
			role: {
				slug: roleSlug,
			},
			lastActiveAt: new Date(),
		});

		this.logger.info(`✅ Successfully created user:`);
		this.logger.info(`   Email: ${user.email}`);
		this.logger.info(`   ID: ${user.id}`);
		this.logger.info(`   Role: ${user.role.slug}`);
		this.logger.info(`   Personal Project ID: ${project.id}`);
		this.logger.info(`   Personal Project Name: ${project.name}`);
	}

	async catch(error: Error): Promise<void> {
		this.logger.error('Error creating user. See log messages for details.');
		this.logger.error(error.message);
		process.exit(1);
	}
}
